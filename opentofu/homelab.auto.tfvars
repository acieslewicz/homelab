proxmox_node      = "proxmox-01"
proxmox_datastore = "local-lvm"

cluster_name       = "homelab"
talos_version      = "v1.14.7"
kubernetes_version = "v1.37.1"

cluster_gateway     = "192.168.100.1"
cluster_cidr_prefix = 24
cluster_vip         = "192.168.100.70"
cluster_nameservers = ["9.9.9.9", "149.112.112.112"]

talos_nodes = {
  talos-cp1 = {
    ip      = "192.168.100.71"
    cores   = 4
    memory  = 8192
    disk_gb = 40
  }
  talos-cp2 = {
    ip      = "192.168.100.72"
    cores   = 4
    memory  = 8192
    disk_gb = 40
  }
  talos-cp3 = {
    ip      = "192.168.100.73"
    cores   = 4
    memory  = 8192
    disk_gb = 40
  }
}
