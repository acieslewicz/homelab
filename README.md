# Homelab Configuration

Homelab infrastructure managed with OpenTofu, Talos Linux, Kubernetes (Cilium, ArgoCD, External Secrets, `cert-manager`), and `just`, running on Proxmox VE with secrets stored in Bitwarden Secrets Manager.

## Repository Layout

- `opentofu/` — Proxmox VM provisioning and Talos Linux cluster bootstrap
- `kubernetes/` — GitOps manifests managed by ArgoCD:
  - `root.yaml` & `bootstrap/` — App-of-Apps, Gateway API CRDs, Cilium, ArgoCD self-management, and `ApplicationSet`s
  - `cilium/` & `argocd/` — Shared Helm values and manifests used by both bootstrap and ArgoCD
  - `infra/` — Cluster infrastructure (`cert-manager`, `external-secrets`, `gateway`)
  - `apps/` — Self-hosted workloads
- `just/` — Modular `just` recipes (`tofu`, `bootstrap`, `cluster`, `argocd`)
- `ansible/` — Weekly maintenance playbooks for standalone Linux servers (`EXT-ML-001`)

## Getting Started

### Prerequisites

Install `just`, `tofu`, `bws`, `talosctl`, `kubectl`, and `helm`, then export your Bitwarden Secrets Manager token (scoped to the `config` project):

```bash
export BWS_ACCESS_TOKEN="<token>"
just check
```

> In-cluster Kubernetes secrets live in a separate Bitwarden `kubernetes` project accessed by a read-only `kubernetes-eso` machine account whose token is stored in the `config` project as `k8s_bws_access_token`.

### Common Workflows

Run `just` to browse all available modules and recipes.

- **Connect from a new machine** (pulls `talosconfig` and `kubeconfig` from remote S3 state):
  ```bash
  just tofu init
  just bootstrap config
  just cluster status
  ```
- **Bootstrap the cluster from scratch** (OpenTofu → Cilium → ESO token → ArgoCD GitOps):
  ```bash
  just bootstrap full
  ```
- **ArgoCD UI**: https://argocd.home.tinymagellanic.cloud (or `just argocd ui` for a break-glass port-forward)

## Network Allocation (`192.168.100.0/24`)

Keep these ranges outside the UniFi DHCP pool (e.g. set DHCP to `.100`–`.199`), and add a UniFi local wildcard DNS record pointing `*.home.tinymagellanic.cloud` → `192.168.100.200`:

| Range | Purpose |
| --- | --- |
| `192.168.100.1` | Gateway |
| `192.168.100.70` | Kubernetes control-plane VIP |
| `192.168.100.71`–`.73` | Talos control-plane nodes (`talos-cp1`–`talos-cp3`) |
| `192.168.100.200` | Cilium Gateway (`gateway-pool`, `*.home.tinymagellanic.cloud`) |
| `192.168.100.201`–`.250` | Cilium L2 LoadBalancer IP pool (`lan-pool`) |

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
