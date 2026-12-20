[private]
default:
    @just --list argocd

[doc("Show ArgoCD applications and sync status")]
status:
    kubectl -n argocd get applications

[doc("Port-forward ArgoCD UI to http://localhost:8080")]
ui port="8080":
    @echo "ArgoCD UI: http://localhost:{{port}} (user: admin)"
    kubectl -n argocd port-forward svc/argocd-server {{port}}:80
