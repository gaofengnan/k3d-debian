![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/k3d-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/k3d-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/k3d-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/k3d-debian)

<h1>
   <p align="center">
     <a href="https://k3d.io/"><img src="https://github.com/dariogriffo/k3d-debian/blob/main/k3d-logo.svg" alt="k3d Logo" width="220" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/k3d-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>k3d for Debian
   </p>
</h1>
<p align="center">
 k3d runs k3s Kubernetes clusters inside Docker containers: create, scale and throw away local clusters in seconds.
</p>

# k3d for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [k3d](https://github.com/k3d-io/k3d/) hosted at [deb.griffo.io](https://deb.griffo.io)

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All distributions
- arm64 (aarch64) - All distributions
- armhf (ARMv7) - All distributions
- i386 - Debian distributions (Ubuntu has no i386 release)

Upstream's 32-bit ARM build targets ARMv7 (GOARM=7), so armel is not
available; neither are riscv64, ppc64el or s390x, which upstream doesn't build.

k3d is a statically linked Go binary with no library dependencies. The
package ships upstream's release binary, checked against upstream's
`checksums.txt`, plus bash, zsh and fish completions generated with
`k3d completion`.

### Docker is required, but not installed for you

k3d creates its cluster nodes as Docker containers, so it needs a Docker
daemon at runtime. The package only **suggests** `docker.io | docker-ce`
instead of depending on it, so you can use the archive's `docker.io`,
Docker's own `docker-ce`, or a remote engine through `DOCKER_HOST`. Your user
needs access to the Docker socket (the `docker` group). `kubectl` is not
included either.

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the k3d source code, see
[k3d](https://github.com/k3d-io/k3d/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-k3d-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-k3d-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/k3d-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y k3d
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/k3d-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <k3d_version> <build_version> <architecture>
# Example: ./build.sh 5.9.0 1 arm64
```

### Build for all architectures
```sh
./build.sh <k3d_version> <build_version> all
# Example: ./build.sh 5.9.0 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, i386, armhf)

## Disclaimer

- This repo is not open for issues related to k3d. This repo is only for _unofficial_ Debian packaging.
