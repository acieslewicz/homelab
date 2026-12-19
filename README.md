# Homelab Configuration

Homelab infrastructure managed with OpenTofu, Talos Linux, Kubernetes (Cilium), and `just`, running on Proxmox VE with secrets stored in Bitwarden Secrets Manager.

## Repository Layout

- `opentofu/` — Proxmox VM provisioning and Talos Linux cluster bootstrap
- `kubernetes/` — Kubernetes manifests and Helm values
- `just/` — Modular `just` recipes (`tofu`, `bootstrap`, `cluster`)

## Getting Started

### Prerequisites

Install `just`, `tofu`, `bws`, `talosctl`, `kubectl`, and `helm`, then export your Bitwarden Secrets Manager token:

```bash
export BWS_ACCESS_TOKEN="<token>"
just check
```

### Common Workflows

Run `just` to browse all available modules and recipes.

- **Connect from a new machine** (pulls `talosconfig` and `kubeconfig` from remote S3 state):
  ```bash
  just tofu init
  just bootstrap config
  just cluster status
  ```
- **Bootstrap the cluster from scratch**:
  ```bash
  just bootstrap full
  ```

## Network Allocation (`192.168.100.0/24`)

Keep these ranges outside the UniFi DHCP pool (e.g. set DHCP to `.100`–`.199`):

| Range | Purpose |
| --- | --- |
| `192.168.100.1` | Gateway |
| `192.168.100.70` | Kubernetes control-plane VIP |
| `192.168.100.71`–`.73` | Talos control-plane nodes (`talos-cp1`–`talos-cp3`) |
| `192.168.100.200`–`.250` | Cilium L2 LoadBalancer IP pool |

## Proxmox Configuration

- Run the community post-PVE install script:
  ```bash
  bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/tools/pve/post-pve-install.sh)"
  ```

- Enable the **`Import`** content type on `local` storage (**Datacenter → Storage → `local` → Edit → Content → Import**) so OpenTofu can download Talos `.qcow2` images via the Proxmox API without SSH.

- [Set up a management user](https://registry.terraform.io/providers/bpg/proxmox/latest/docs#authentication):
  ```bash
  sudo pveum user add opentofu@pve
  sudo pveum role add Opentofu -privs "Datastore.AllocateSpace Datastore.AllocateTemplate Datastore.Audit Sys.Audit Sys.Modify VM.Allocate VM.Audit VM.Clone VM.Config.CDROM VM.Config.Cloudinit VM.Config.CPU VM.Config.Disk VM.Config.HWType VM.Config.Memory VM.Config.Network VM.Config.Options VM.PowerMgmt"
  sudo pveum aclmod / -user opentofu@pve -role Opentofu
  sudo pveum user token add opentofu@pve provider --privsep=0
  ```

- [Configure ACME](https://pve.proxmox.com/wiki/Certificate_Management)
