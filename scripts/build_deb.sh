#!/usr/bin/env bash
# Build a .deb package of ckb-next for the Debian/Ubuntu release this script is run on.
# Installing it replaces an earlier installation from source in /usr/local.
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ $EUID -eq 0 ]]; then
    echo "Please run this script as a regular user. Building does not need root." >&2
    exit 1
fi

packages=(build-essential cmake dpkg-dev file git
    qt6-base-dev qt6-base-private-dev qt6-tools-dev qt6-wayland qt6-wayland-dev wayland-protocols
    libquazip1-qt6-dev zlib1g-dev libudev-dev libpulse-dev
    libxcb1-dev libxcb-ewmh-dev libxcb-screensaver0-dev)
missing=()
for package in "${packages[@]}"; do
    [[ "$(dpkg-query -W -f='${db:Status-Status}' "$package" 2>/dev/null)" == installed ]] || missing+=("$package")
done
if (( ${#missing[@]} )); then
    echo "Missing packages. Install them with:" >&2
    echo "  sudo apt install ${missing[*]}" >&2
    exit 1
fi

# The package version is taken from git
if ! git describe --tags >/dev/null 2>&1; then
    echo "Unable to determine the version. Use a git clone that includes the tags (git fetch --tags)." >&2
    exit 1
fi

build=build-deb
rm -rf "$build"
cmake -S . -B "$build" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DUDEV_RULE_DIRECTORY=/usr/lib/udev/rules.d \
    -DFORCE_INIT_SYSTEM=systemd \
    -DDISABLE_UPDATER=ON
cmake --build "$build" -j "${JOBS:-$(nproc)}"
(cd "$build" && cpack -G DEB)

version=$(dpkg-deb -f "$build/ckb-next.deb" Version)
arch=$(dpkg-deb -f "$build/ckb-next.deb" Architecture)
package="ckb-next_${version}_${arch}.deb"
mv "$build/ckb-next.deb" "$package"

echo
echo "Created $package. Close the ckb-next GUI, then install it with:"
echo "  sudo apt install ./$package"
