mod argocd 'just/argocd.just'
mod bootstrap 'just/bootstrap.just'
mod cluster 'just/cluster.just'
mod tofu 'just/tofu.just'

[private]
default:
    @just --list

[doc("Check required CLI tools and environment")]
check:
    #!/usr/bin/env bash
    set -euo pipefail
    missing=0
    for tool in tofu bws talosctl kubectl helm; do
        if path=$(command -v "$tool"); then
            printf "[ok]      %-16s %s\n" "$tool" "$path"
        else
            printf "[missing] %-16s not found in PATH\n" "$tool"
            missing=1
        fi
    done
    if [[ -n "${BWS_ACCESS_TOKEN:-}" ]]; then
        printf "[ok]      %-16s set\n" "BWS_ACCESS_TOKEN"
    else
        printf "[missing] %-16s not set in environment\n" "BWS_ACCESS_TOKEN"
        missing=1
    fi
    exit "$missing"
