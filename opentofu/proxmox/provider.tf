terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.125.2"
    }
    bitwarden = {
      source  = "maxlaverse/bitwarden"
      version = "0.21.0"
    }
  }
}