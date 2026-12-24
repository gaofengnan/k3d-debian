#!/bin/sh
# Generate k3d's bash, zsh and fish completions into a package root.
#
# Usage: gen-completions.sh <k3d-binary> <package-root>
#
# Used by build_debian.sh (Docker path) and debian/rules (source path), so the
# two packages ship identical completions. k3d generates them with cobra
# (`k3d completion <shell>`); they are the same for every architecture.
#
# The paths below don't collide with the archives' own k3d fallbacks
# (bash-completion's _k3d loader, fish-common's completions/k3d.fish): both
# shells look in these package directories first, so ours take over.
set -eu

K3D=$1
ROOT=$2

# Keep any config or cache k3d might touch out of the builder's home.
FAKE_HOME=$(mktemp -d)
trap 'rm -rf "$FAKE_HOME"' EXIT
run() {
    HOME="$FAKE_HOME" XDG_CONFIG_HOME="$FAKE_HOME/.config" XDG_CACHE_HOME="$FAKE_HOME/.cache" "$K3D" "$@"
}

BASH_DIR="$ROOT/usr/share/bash-completion/completions"
ZSH_DIR="$ROOT/usr/share/zsh/vendor-completions"
FISH_DIR="$ROOT/usr/share/fish/vendor_completions.d"
mkdir -p "$BASH_DIR" "$ZSH_DIR" "$FISH_DIR"

run completion bash > "$BASH_DIR/k3d"
run completion zsh  > "$ZSH_DIR/_k3d"
run completion fish > "$FISH_DIR/k3d.fish"

# Fail loudly if the output is empty or not what cobra normally emits.
grep -q '__start_k3d' "$BASH_DIR/k3d"
grep -q '^#compdef k3d' "$ZSH_DIR/_k3d"
grep -q '^complete -c k3d ' "$FISH_DIR/k3d.fish"

chmod 644 "$BASH_DIR/k3d" "$ZSH_DIR/_k3d" "$FISH_DIR/k3d.fish"
