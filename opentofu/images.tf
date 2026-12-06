resource "talos_image_factory_schematic" "proxmox" {
  schematic = yamlencode({
    customization = {
      systemExtensions = {
        officialExtensions = [
          "siderolabs/iscsi-tools",
          "siderolabs/qemu-guest-agent",
          "siderolabs/util-linux-tools",
        ]
      }
    }
  })
}

resource "proxmox_download_file" "talos_nocloud" {
  content_type = "import"
  datastore_id = "local"
  node_name    = var.proxmox_node

  url       = "https://factory.talos.dev/image/${talos_image_factory_schematic.proxmox.id}/${var.talos_version}/nocloud-amd64.qcow2"
  file_name = "talos-${var.talos_version}-${substr(talos_image_factory_schematic.proxmox.id, 0, 8)}-nocloud-amd64.qcow2"
  overwrite = false
}
