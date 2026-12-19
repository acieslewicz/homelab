bootstrap_dir := source_directory() / "../kubernetes/bootstrap"
gateway_api_version := shell("awk '/targetRevision:/ { print $2; exit }' \"$1\" | tr -d '\"\\047'", bootstrap_dir / "gateway-api.yaml")
cilium_version := shell("awk '/chart:/ { c=1 } c && /targetRevision:/ { print $2; exit }' \"$1\" | tr -d '\"\\047'", bootstrap_dir / "cilium.yaml")
argocd_version := shell("awk '/chart:/ { c=1 } c && /targetRevision:/ { print $2; exit }' \"$1\" | tr -d '\"\\047'", bootstrap_dir / "argocd.yaml")

[private]
default:
    @just --list bootstrap

[private]
wait-for-api:
    #!/usr/bin/env bash
    set -euo pipefail
    echo "Waiting for Kubernetes API..."
    until kubectl get nodes 2>/dev/null | grep -qE "NotReady|Ready"; do
        sleep 5
    done

[doc("Bootstrap everything from scratch")]
full:
    just check
    just bootstrap::cluster
    just bootstrap::cilium
    just bootstrap::secrets
    just bootstrap::argocd

[doc("Provision VMs, bootstrap Talos, and export configs")]
cluster *args:
    just tofu::init
    just tofu::apply {{args}}
    just bootstrap::config

[doc("Export talosconfig and kubeconfig")]
config:
    #!/usr/bin/env bash
    set -euo pipefail
    mkdir -p "$HOME/.talos" "$HOME/.kube"
    talos_tmp=$(mktemp)
    kube_tmp=$(mktemp)
    trap 'rm -f "$talos_tmp" "$kube_tmp"' EXIT
    just tofu::output -raw talosconfig > "$talos_tmp"
    just tofu::output -raw kubeconfig > "$kube_tmp"
    chmod 600 "$talos_tmp" "$kube_tmp"
    mv "$talos_tmp" "$HOME/.talos/config"
    mv "$kube_tmp" "$HOME/.kube/config"
    echo "Updated $HOME/.talos/config and $HOME/.kube/config"

[doc("Install Gateway API CRDs, Cilium CNI, and L2 pool")]
[working-directory('../kubernetes')]
cilium: wait-for-api
    kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/{{gateway_api_version}}/standard-install.yaml
    helm upgrade --install cilium oci://quay.io/cilium/charts/cilium \
        --version {{cilium_version}} \
        --namespace kube-system \
        -f cilium/values.yaml
    kubectl -n kube-system rollout status daemonset/cilium --timeout=180s
    kubectl -n kube-system rollout status deployment/cilium-operator --timeout=120s
    kubectl -n kube-system rollout status daemonset/cilium-envoy --timeout=120s
    kubectl -n kube-system rollout status deployment/coredns --timeout=120s
    kubectl apply -f cilium/l2-pool.yaml
    just cluster::health --wait-timeout 5m

[doc("Seed Bitwarden access token secret for External Secrets Operator")]
secrets: wait-for-api
    kubectl create namespace external-secrets --dry-run=client -o yaml | kubectl apply --server-side -f -
    @bws run -- 'printf "%s" "${k8s_bws_access_token:?k8s_bws_access_token missing from Bitwarden}" | kubectl create secret generic bitwarden-access-token --namespace external-secrets --from-file=token=/dev/stdin --dry-run=client -o yaml | kubectl apply --server-side -f -'

[doc("Install ArgoCD and apply root GitOps application")]
[working-directory('../kubernetes')]
argocd: wait-for-api
    helm upgrade --install argocd oci://ghcr.io/argoproj/argo-helm/argo-cd \
        --version {{argocd_version}} \
        --namespace argocd \
        --create-namespace \
        -f argocd/values.yaml
    kubectl -n argocd rollout status deployment/argocd-server --timeout=180s
    kubectl -n argocd rollout status deployment/argocd-repo-server --timeout=180s
    kubectl -n argocd rollout status statefulset/argocd-application-controller --timeout=180s
    kubectl apply --server-side -f root.yaml
