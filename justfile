mod bootstrap 'just/bootstrap.just'
mod cluster 'just/cluster.just'
mod tofu 'just/tofu.just'

[private]
default:
    @just --list
