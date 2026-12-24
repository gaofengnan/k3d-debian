<div align="center">

# k3d

> Fork of [dariogriffo/k3d-debian](https://github.com/dariogriffo/k3d-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

**Little helper to run CNCF's k3s in Docker.**

![GitHub Release](https://img.shields.io/github/v/release/k3d-io/k3d?display_name=tag)
![GitHub License](https://img.shields.io/github/license/k3d-io/k3d)

</div>

## About

k3d creates and manages [k3s](https://k3s.io/) Kubernetes clusters whose nodes
are Docker containers. `k3d cluster create dev` starts a one-node cluster with
a load balancer in front of it and merges its kubeconfig into
`~/.kube/config`; add `--servers 3 --agents 2` for a multi-node one. k3d can
also create a local image registry (`k3d registry create`), import images from
the host into a cluster (`k3d image import`), and start, stop, restart and
delete clusters and nodes.

Bash, zsh and fish completions are included.

## Requirements

k3d talks to a Docker daemon, which this package does not pull in: install
`docker.io` (Debian/Ubuntu) or `docker-ce` (Docker's own repository), or point
`DOCKER_HOST` at a remote engine. Your user needs access to the Docker socket
(the `docker` group) or you run k3d with sudo.

k3d does not install `kubectl`; use any `kubectl` to talk to the clusters it
creates.

**[Read the documentation](https://k3d.io/)**
