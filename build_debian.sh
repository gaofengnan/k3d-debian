K3D_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$K3D_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <k3d_version> <build_version> [architecture]"
    echo "Example: $0 5.9.0 1 arm64"
    echo "Example: $0 5.9.0 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, i386, armhf, all"
    exit 1
fi

# Upstream tags carry a "v" prefix (e.g. v5.9.0). Each Linux asset is a bare
# binary (no tarball), and checksums.txt lists them as "_dist/<asset>".
UPSTREAM_URL="https://github.com/k3d-io/k3d/releases/download/v${K3D_VERSION}"

# Map a Debian architecture to upstream's asset name. The Linux binaries are
# static Go binaries (CGO off), so they run on every suite and need no
# library dependencies. Upstream's "arm" build is GOARM=7: it serves armhf,
# but not armel (ARMv5).
get_k3d_release() {
    local arch=$1
    case "$arch" in
        "amd64") echo "k3d-linux-amd64" ;;
        "arm64") echo "k3d-linux-arm64" ;;
        "i386")  echo "k3d-linux-386" ;;
        "armhf") echo "k3d-linux-arm" ;;
        *)       echo "" ;;
    esac
}

# Download one binary into a directory of its own, checked against upstream's
# checksums.txt.
download_release() {
    local release=$1

    rm -rf "$release" || true
    mkdir -p "$release"

    if ! wget -q -O "$release/k3d" "${UPSTREAM_URL}/${release}"; then
        echo "❌ Failed to download ${release}"
        return 1
    fi

    if ! wget -q -O "$release/checksums.txt" "${UPSTREAM_URL}/checksums.txt"; then
        echo "❌ Failed to download checksums.txt"
        return 1
    fi
    sum=$(awk -v f="_dist/${release}" '$2 == f { print $1 }' "$release/checksums.txt")
    rm -f "$release/checksums.txt"
    if [ -z "$sum" ] || ! echo "$sum  $release/k3d" | sha256sum -c --quiet -; then
        echo "❌ Checksum verification failed for ${release}"
        return 1
    fi
    chmod +x "$release/k3d"
}

# Shell completions come from running k3d, and they are the same for every
# architecture, so they are generated once with the binary that runs on this
# machine (the arm64 binary can't run in the amd64 build image).
generate_completions() {
    local native_arch native_release

    case "$(uname -m)" in
        x86_64)        native_arch=amd64 ;;
        aarch64|arm64) native_arch=arm64 ;;
        *) echo "❌ No k3d binary runs on $(uname -m) to generate completions"; return 1 ;;
    esac
    native_release=$(get_k3d_release "$native_arch")

    if ! download_release "$native_release"; then
        echo "❌ Failed to download k3d to generate completions"
        return 1
    fi

    rm -rf completions
    if ! sh debian/gen-completions.sh "$native_release/k3d" completions; then
        echo "❌ Failed to generate shell completions"
        return 1
    fi
    rm -rf "$native_release"
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local k3d_release

    k3d_release=$(get_k3d_release "$build_arch")
    if [ -z "$k3d_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64, i386, armhf"
        return 1
    fi

    echo "Building for architecture: $build_arch using $k3d_release"

    if ! download_release "$k3d_release"; then
        echo "❌ Failed to prepare k3d binary for $build_arch"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture.
    # The fixed ~griffo keeps it below a distro's own build of the same version.
    FULL_VERSION="$K3D_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "k3d-$build_arch" \
        --build-arg K3D_VERSION="$K3D_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg K3D_RELEASE="$k3d_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "k3d-$build_arch")"
    if ! docker cp "$id:/k3d_$FULL_VERSION.deb" - > "./k3d_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./k3d_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    rm -rf "$k3d_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

if ! generate_completions; then
    exit 1
fi

if [ "$ARCH" = "all" ]; then
    echo "🚀 Building k3d $K3D_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # Every Linux architecture upstream publishes that the mirror carries
    ARCHITECTURES=("amd64" "arm64" "i386" "armhf")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi
        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la k3d_*.deb
else
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi

rm -rf completions
