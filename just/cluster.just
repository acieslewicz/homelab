[private]
default:
    @just --list cluster

[doc("Run Talos cluster health check")]
health *args:
    talosctl health -n "$(talosctl config info | awk '/^Nodes:/ { gsub(/,/, "", $2); print $2 }')" {{args}}

[doc("Show nodes, etcd quorum, and VIP holder")]
status:
    @echo "=== Nodes ==="
    @kubectl get nodes -o wide
    @echo ""
    @echo "=== etcd ==="
    @talosctl etcd status
    @echo ""
    @echo "=== VIP ==="
    @talosctl get addresses | grep -E 'eth0/.*/32'

[doc("Check etcd member status across all control planes")]
etcd:
    talosctl etcd status

[doc("Show which node currently holds the control-plane VIP")]
vip:
    @talosctl get addresses | grep -E 'eth0/.*/32'

[doc("Open interactive Talos dashboard")]
dashboard *args:
    talosctl dashboard {{args}}
