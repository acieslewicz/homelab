nodes := "192.168.100.71,192.168.100.72,192.168.100.73"
primary_node := "192.168.100.71"
vip := "192.168.100.70"

[private]
default:
    @just --list cluster

[doc("Run Talos cluster health check")]
health:
    talosctl health -n {{primary_node}}

[doc("Show nodes, etcd quorum, and VIP holder")]
status:
    @echo "=== Nodes ==="
    @kubectl get nodes -o wide
    @echo ""
    @echo "=== etcd ==="
    @talosctl etcd status -n {{nodes}}
    @echo ""
    @echo "=== VIP ({{vip}}) ==="
    @talosctl get addresses -n {{nodes}} | grep {{vip}}

[doc("Check etcd member status across all control planes")]
etcd:
    talosctl etcd status -n {{nodes}}

[doc("Show which node currently holds the control-plane VIP")]
vip:
    @talosctl get addresses -n {{nodes}} | grep {{vip}}

[doc("Open interactive Talos dashboard for a node")]
dashboard node=primary_node:
    talosctl dashboard -n {{node}}
