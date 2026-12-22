terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.127.0"
    }
    bitwarden = {
      source  = "maxlaverse/bitwarden"
      version = "0.24.0"
    }
    talos = {
      source  = "siderolabs/talos"
      version = "0.12.0"
    }
  }
}

provider "bitwarden" {
  access_token          = var.bws_access_token
  client_implementation = "embedded"
}

provider "proxmox" {
  endpoint  = ephemeral.bitwarden_secret.proxmox_endpoint.value
  api_token = ephemeral.bitwarden_secret.proxmox_access_token.value
}

provider "talos" {}
