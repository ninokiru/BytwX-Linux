#!/usr/bin/env bash
# BytwX Linux — one-shot build wrapper (L1).
# Usage: ./build.sh            (root — CI container, Debian 13)
#        sudo ./build.sh       (Debian/Ubuntu host)
# Result: bytwx-linux-amd64.hybrid.iso + SHA256SUMS.txt in the repo root.
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    if command -v sudo >/dev/null; then
        exec sudo bash "$0" "$@"
    fi
    echo "error: live-build needs root (debootstrap mounts)." >&2
    exit 1
fi

command -v lb >/dev/null || { echo "error: install live-build (apt install live-build)" >&2; exit 1; }
echo "build base: $(. /etc/os-release && echo "$PRETTY_NAME") (container) -> target: Ubuntu 26.04 resolute (live-build)";

lb clean --all >/dev/null 2>&1 || true
lb config
lb build

# live-build emits live-image-<arch>.hybrid.iso by default; normalize the
# artifact name for release purposes.
SRC_ISO="live-image-amd64.hybrid.iso"
ISO="bytwx-linux-amd64.hybrid.iso"

if [ ! -f "$SRC_ISO" ]; then
    echo "BUILD FAILED: $SRC_ISO not produced" >&2
    ls -la *.iso 2>/dev/null || echo "no ISO files present" >&2
    exit 1
fi

mv -f "$SRC_ISO" "$ISO"

# Acceptance: exists, size > 0 and plausible, checksum generated and verified.
SIZE=$(stat -c %s "$ISO")
if [ "$SIZE" -le 0 ]; then
    echo "BUILD FAILED: ISO size is $SIZE" >&2
    exit 1
fi
if [ "$SIZE" -lt 100000000 ]; then
    echo "BUILD FAILED: ISO suspiciously small ($SIZE bytes)" >&2
    exit 1
fi

sha256sum "$ISO" > SHA256SUMS.txt
sha256sum -c SHA256SUMS.txt

echo
echo "BUILD OK: $ISO ($SIZE bytes)"
echo "Checksums: SHA256SUMS.txt (verified)"
