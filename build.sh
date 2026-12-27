#!/usr/bin/env bash
# BytwX Linux — one-shot build wrapper (L1).
# Usage: sudo ./build.sh
# Result: bytwx-linux-amd64.hybrid.iso + SHA256SUMS in the repo root.
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    echo "error: live-build needs root (debootstrap mounts). Run: sudo $0" >&2
    exit 1
fi

command -v lb >/dev/null || { echo "error: install live-build (apt install live-build)" >&2; exit 1; }

lb clean --all >/dev/null 2>&1 || true
lb config
lb build

ISO="bytwx-linux-amd64.hybrid.iso"
if [ -f "$ISO" ]; then
    sha256sum "$ISO" > SHA256SUMS.txt
    echo
    echo "BUILD OK: $ISO"
    echo "Checksums: SHA256SUMS.txt"
else
    echo "BUILD FAILED: ISO not produced" >&2
    exit 1
fi
