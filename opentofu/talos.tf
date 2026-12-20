locals {
  talos_node_ips          = [for name in sort(keys(var.talos_nodes)) : var.talos_nodes[name].ip]
  primary_control_node_ip = local.talos_node_ips[0]
  cluster_endpoint        = "https://${var.cluster_vip}:6443"
  talos_install_image     = "factory.talos.dev/nocloud-installer/${talos_image_factory_schematic.proxmox.id}:${var.talos_version}"
}

resource "talos_machine_secrets" "cluster" {
  talos_version = var.talos_version
}

data "talos_client_configuration" "cluster" {
  cluster_name         = var.cluster_name
  client_configuration = talos_machine_secrets.cluster.client_configuration
  endpoints            = local.talos_node_ips
  nodes                = local.talos_node_ips
}

data "talos_machine_configuration" "controlplane" {
  cluster_name       = var.cluster_name
  cluster_endpoint   = local.cluster_endpoint
  machine_type       = "controlplane"
  machine_secrets    = talos_machine_secrets.cluster.machine_secrets
  kubernetes_version = var.kubernetes_version
  talos_version      = var.talos_version

  config_patches = [
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "UnattendedInstallConfig"
      installer = {
        image = local.talos_install_image
      }
      provisioning = {
        diskSelector = {
          match = "disk.dev_path == '/dev/vda'"
        }
      }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "ResolverConfig"
      nameservers = [
        for ns in var.cluster_nameservers : {
          address = ns
        }
      ]
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeletConfig"
      config = {
        serverTLSBootstrap = true
      }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeNodeConfig"
      taints = {
        "node-role.kubernetes.io/control-plane" = {
          "$patch" = "delete"
        }
      }
      labels = {
        "node.kubernetes.io/exclude-from-external-load-balancers" = {
          "$patch" = "delete"
        }
        "topology.kubernetes.io/region" = var.cluster_name
        "topology.kubernetes.io/zone"   = var.proxmox_node
      }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeFlannelCNIConfig"
      "$patch"   = "delete"
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeProxyConfig"
      enabled    = false
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "Layer2VIPConfig"
      name       = var.cluster_vip
      link       = "eth0"
    }),
  ]
}

resource "talos_machine_configuration_apply" "controlplane" {
  for_each = var.talos_nodes

  depends_on = [proxmox_virtual_environment_vm.talos]

  client_configuration        = talos_machine_secrets.cluster.client_configuration
  machine_configuration_input = data.talos_machine_configuration.controlplane.machine_configuration
  node                        = each.value.ip
  endpoint                    = each.value.ip
}

resource "talos_machine_bootstrap" "cluster" {
  depends_on = [talos_machine_configuration_apply.controlplane]

  client_configuration = talos_machine_secrets.cluster.client_configuration
  node                 = local.primary_control_node_ip
  endpoint             = local.primary_control_node_ip
}

resource "talos_cluster_kubeconfig" "cluster" {
  depends_on = [talos_machine_bootstrap.cluster]

  client_configuration = talos_machine_secrets.cluster.client_configuration
  node                 = local.primary_control_node_ip
  endpoint             = local.primary_control_node_ip
}
