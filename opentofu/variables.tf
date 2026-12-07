variable "s3_endpoint" {
  description = "Endpoint for S3 storage"
  type        = string
}

variable "bws_access_token" {
  description = "Access Token for BWS"
  type        = string
  sensitive   = true
}

variable "proxmox_node" {
  description = "Target Proxmox VE node name"
  type        = string
}

variable "proxmox_datastore" {
  description = "Target Proxmox datastore for VM disks and cloud-init"
  type        = string
}

variable "cluster_name" {
  description = "Name of the Talos Kubernetes cluster"
  type        = string
}

variable "talos_version" {
  description = "Talos Linux version to deploy"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version to deploy"
  type        = string
}

variable "cluster_gateway" {
  description = "Default IPv4 gateway for Talos nodes"
  type        = string
}

variable "cluster_cidr_prefix" {
  description = "IPv4 CIDR prefix length for Talos nodes"
  type        = number
}

variable "cluster_vip" {
  description = "Virtual IP for the Kubernetes control plane"
  type        = string
}

variable "cluster_nameservers" {
  description = "DNS servers for Talos nodes"
  type        = list(string)
}

variable "talos_nodes" {
  description = "Map of Talos cluster nodes and their VM configurations"
  type = map(object({
    ip      = string
    cores   = number
    memory  = number
    disk_gb = number
  }))
}
