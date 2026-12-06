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
  default     = "proxmox-01"
}

variable "talos_version" {
  description = "Talos Linux version to deploy"
  type        = string
  default     = "v1.14.7"
}
