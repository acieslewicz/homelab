resource "proxmox_virtual_environment_vm" "talos" {
  for_each = var.talos_nodes

  name            = each.key
  node_name       = var.proxmox_node
  tags            = ["tofu", "talos"]
  on_boot         = true
  stop_on_destroy = true

  agent {
    enabled = true
  }

  cpu {
    cores = each.value.cores
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  disk {
    datastore_id = var.proxmox_datastore
    import_from  = proxmox_download_file.talos_nocloud.id
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = each.value.disk_gb
  }

  network_device {
    bridge = "vmbr0"
  }

  operating_system {
    type = "l26"
  }

  initialization {
    datastore_id = var.proxmox_datastore

    dns {
      servers = var.cluster_nameservers
    }

    ip_config {
      ipv4 {
        address = "${each.value.ip}/${var.cluster_cidr_prefix}"
        gateway = var.cluster_gateway
      }
    }
  }

  # proxmox-csi-plugin dynamically attaches/detaches SCSI disks for PVCs.
  lifecycle {
    ignore_changes = [disk]
  }
}
