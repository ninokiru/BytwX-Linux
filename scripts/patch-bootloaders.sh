#!/usr/bin/env bash
# BytwX Linux — bootloader config patch (L1, unattended boot + serial).
#
# Verified failure mode (CI run evidence): isolinux and GRUB menus block
# forever in headless QEMU (-nographic) — no serial directive, no timeout.
# This script copies live-build's stock bootloader configs into
# config/bootloaders/ (the live-build customization path, live-manual §11.1)
# and patches:
#   syslinux/isolinux.cfg : "serial 0 115200" + prompt 0 + timeout 5 s
#   grub-efi/grub.cfg     : serial terminal + set timeout=5
# Idempotent; safe to run repeatedly. Must run where /usr/share/live/build
# exists (build container), BEFORE lb config/lb build.
set -euo pipefail

LB_DATA=/usr/share/live/build/bootloaders
[ -d "$LB_DATA" ] || { echo "error: $LB_DATA not found (run inside the build container)" >&2; exit 1; }

mkdir -p config/bootloaders

# --- syslinux (BIOS / isolinux) --------------------------------------------
if [ -d "$LB_DATA/syslinux" ]; then
    # Overlay copy: keep existing customization if already present.
    cp -r "$LB_DATA/syslinux" config/bootloaders/syslinux.tmp.$$
    if [ -d config/bootloaders/syslinux ]; then
        cp -r config/bootloaders/syslinux.tmp.$$/* config/bootloaders/syslinux/
        rm -rf config/bootloaders/syslinux.tmp.$$
    else
        mv config/bootloaders/syslinux.tmp.$$ config/bootloaders/syslinux
    fi

    SYS_CFG=$(find config/bootloaders/syslinux -maxdepth 1 -name 'isolinux.cfg' | head -1)
    if [ -n "$SYS_CFG" ]; then
        grep -q '^serial ' "$SYS_CFG" || sed -i '1i serial 0 115200' "$SYS_CFG"
        grep -q '^prompt ' "$SYS_CFG" || sed -i '/^serial /a prompt 0' "$SYS_CFG"
        # TIMEOUT in centiseconds; 50 = 5 s auto-boot of the default entry.
        if grep -q '^timeout ' "$SYS_CFG"; then
            sed -i 's/^timeout .*/timeout 50/' "$SYS_CFG"
        else
            sed -i '/^prompt /a timeout 50' "$SYS_CFG"
        fi
        echo "patched: $SYS_CFG (serial + prompt 0 + timeout 50)"
    else
        echo "note: no isolinux.cfg in overlay; syslinux layout differs:" >&2
        find config/bootloaders/syslinux -maxdepth 1 -type f | head >&2
    fi
else
    echo "note: no syslinux bootloader data shipped by this live-build" >&2
fi

# --- grub-efi (UEFI) ---------------------------------------------------------
if [ -d "$LB_DATA/grub-efi" ]; then
    cp -r "$LB_DATA/grub-efi" config/bootloaders/grub-efi.tmp.$$
    if [ -d config/bootloaders/grub-efi ]; then
        cp -r config/bootloaders/grub-efi.tmp.$$/* config/bootloaders/grub-efi/
        rm -rf config/bootloaders/grub-efi.tmp.$$
    else
        mv config/bootloaders/grub-efi.tmp.$$ config/bootloaders/grub-efi
    fi

    GRUB_CFG=$(find config/bootloaders/grub-efi -maxdepth 1 -name 'grub.cfg' | head -1)
    if [ -n "$GRUB_CFG" ]; then
        grep -q '^serial ' "$GRUB_CFG" || sed -i '1i serial --unit=0 --speed=115200' "$GRUB_CFG"
        grep -q '^terminal_output' "$GRUB_CFG" \
            || sed -i '/^serial /a terminal_input serial console\nterminal_output serial console' "$GRUB_CFG"
        if grep -q '^set timeout=' "$GRUB_CFG"; then
            sed -i 's/^set timeout=.*/set timeout=5/' "$GRUB_CFG"
        else
            echo 'set timeout=5' >> "$GRUB_CFG"
        fi
        echo "patched: $GRUB_CFG (serial terminal + timeout 5)"
    else
        echo "note: no grub.cfg in overlay; grub-efi layout differs:" >&2
        find config/bootloaders/grub-efi -maxdepth 1 -type f | head >&2
    fi
else
    echo "note: no grub-efi bootloader data shipped by this live-build" >&2
fi

echo "bootloader patch: done"
