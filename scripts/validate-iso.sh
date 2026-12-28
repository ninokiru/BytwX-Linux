#!/usr/bin/env bash
# BytwX Linux — ISO structure validation (L1).
# Verifies the ISO is a real hybrid boot image, not merely "a file that
# exists": El Torito boot entries (BIOS + UEFI), kernel/initrd/squashfs,
# GRUB + isolinux configs, partition table. Writes a validation report.
# Usage: ./scripts/validate-iso.sh <iso> <report-out>
set -uo pipefail

ISO="${1:?usage: validate-iso.sh <iso> <report-out>}"
REPORT="${2:?usage: validate-iso.sh <iso> <report-out>}"

PASS=0; FAIL=0
declare -a LINES

record() { # status name detail
  local status="$1" name="$2" detail="${3:-}"
  LINES+=("[$status] $name${detail:+ — $detail}")
  case "$status" in
    PASS) PASS=$((PASS+1));;
    FAIL)
      FAIL=$((FAIL+1))
      # Emit at record-time so the exact failing check lands in annotations
      # (step-level annotation cap makes end-of-run dumps unreliable).
      echo "::error::VALIDATION FAIL: $name${detail:+ — $detail}"
      ;;
  esac
}

[ -f "$ISO" ] || { echo "ISO not found: $ISO" >&2; exit 2; }
SIZE=$(stat -c %s "$ISO")
record PASS "ISO exists" "$SIZE bytes"
[ "$SIZE" -gt 100000000 ] && record PASS "size plausible" || record FAIL "size too small"

# File type: hybrid ISO must be an ISO 9660 with MBR boot code.
TYPE=$(file -b "$ISO")
case "$TYPE" in
  *"ISO 9660"*"DOS/MBR boot sector"*) record PASS "file type" "$TYPE";;
  *"ISO 9660"*) record FAIL "file type missing MBR boot sector" "$TYPE";;
  *) record FAIL "unexpected file type" "$TYPE";;
esac

# Partition table (hybrid): fdisk should see at least one partition.
if command -v fdisk >/dev/null; then
  FDISK_OUT=$(fdisk -l "$ISO" 2>/dev/null || true)
  if echo "$FDISK_OUT" | grep -qE "Partition (1|2)|Units"; then
    record PASS "partition table present"
  else
    record FAIL "no partition table detected"
  fi
else
  record FAIL "fdisk unavailable"
fi

# El Torito boot catalog: must list BOTH BIOS and UEFI entries.
if command -v xorriso >/dev/null; then
  TORITO=$(xorriso -indev "$ISO" -report_el_torito as_mkisofs 2>/dev/null || true)
  echo "$TORITO" | grep -qiE "El Torito|boot" \
    && record PASS "El Torito catalog readable" \
    || record FAIL "El Torito catalog unreadable"
  echo "$TORITO" | grep -qiE "isolinux|bios" \
    && record PASS "BIOS boot entry (isolinux)" \
    || record FAIL "no BIOS boot entry"
  echo "$TORITO" | grep -qE "efi|ESP" \
    && record PASS "UEFI boot entry" \
    || record FAIL "no UEFI boot entry"

  # Payload files on the ISO.
  # Kernel/initrd carry versioned names on Debian live (live/vmlinuz-<ver>) —
  # check with wildcards, not exact names.
  for f in /boot/grub/grub.cfg /isolinux/isolinux.bin \
           /live/filesystem.squashfs; do
    if xorriso -indev "$ISO" -find "$f" 2>/dev/null | grep -q .; then
      record PASS "ISO contains $f"
    else
      record FAIL "ISO missing $f"
    fi
  done
  # EFI: Debian live trixie places grub at /EFI/debian/grubx64.efi (not
  # /EFI/boot) — check the EFI tree + a grub EFI binary by name.
  if xorriso -indev "$ISO" -find /EFI 2>/dev/null | grep -q .; then
    record PASS "EFI system tree present"
  else
    record FAIL "no EFI tree on ISO"
  fi
  if xorriso -indev "$ISO" -find /EFI -name 'grubx64.efi' 2>/dev/null | grep -q . \
     || xorriso -indev "$ISO" -find /EFI -name 'bootx64.efi' 2>/dev/null | grep -q .; then
    record PASS "grub EFI binary present"
  else
    record FAIL "no grub EFI binary under /EFI"
  fi
  if xorriso -indev "$ISO" -find /live -name 'vmlinuz*' 2>/dev/null | grep -q .; then
    record PASS "kernel present on live filesystem"
  else
    record FAIL "no kernel under /live"
  fi
  if xorriso -indev "$ISO" -find /live -name 'initrd.img*' 2>/dev/null | grep -q .; then
    record PASS "initramfs present on live filesystem"
  else
    record FAIL "no initramfs under /live"
  fi
else
  record FAIL "xorriso unavailable"
fi

# Checksum: regenerate and compare with the recorded file.
if [ -f SHA256SUMS.txt ]; then
  if sha256sum -c SHA256SUMS.txt >/dev/null 2>&1; then
    record PASS "SHA256 matches SHA256SUMS.txt"
  else
    record FAIL "SHA256 mismatch"
  fi
else
  record FAIL "SHA256SUMS.txt missing"
fi

# Package manifest: extract from the squashfs and verify it is populated.
if command -v unsquashfs >/dev/null && command -v xorriso >/dev/null; then
    xorriso -indev "$ISO" -osirrox on         -extract /live/filesystem.squashfs /tmp/filesystem.squashfs >/dev/null 2>&1
    if unsquashfs -f -o 0 -d /tmp/bytwx-sq /tmp/filesystem.squashfs         /etc/bytwx/package-manifest.txt >/dev/null 2>&1         && [ -s /tmp/bytwx-sq/etc/bytwx/package-manifest.txt ]; then
        PKGS=$(wc -l < /tmp/bytwx-sq/etc/bytwx/package-manifest.txt)
        record PASS "package manifest present" "$PKGS packages"
        cp /tmp/bytwx-sq/etc/bytwx/package-manifest.txt package-manifest.txt
        cp /tmp/bytwx-sq/etc/bytwx/build-info.txt build-info.txt 2>/dev/null || true
    else
        record FAIL "package manifest missing/empty in squashfs"
    fi
else
    record FAIL "unsquashfs unavailable"
fi

# No obvious secrets embedded (live shadow check on the squashfs path list is
# a live-boot manual item; here we check nothing credential-like sits in the
# ISO root/grub configs).
if command -v xorriso >/dev/null; then
  if xorriso -indev "$ISO" -osirrox on -extract /boot/grub/grub.cfg /tmp/grub.cfg >/dev/null 2>&1; then
    if grep -qiE "password|secret|token" /tmp/grub.cfg; then
      record FAIL "suspicious credential-like strings in grub.cfg"
    else
      record PASS "grub.cfg free of credential-like strings"
    fi
  fi
fi

{
  echo "BytwX Linux ISO validation report"
  echo "ISO: $ISO"
  echo "Size: $SIZE bytes"
  echo "File type: $TYPE"
  echo "Date: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo
  for line in "${LINES[@]}"; do echo "$line"; done
  echo
  echo "RESULT: PASS=$PASS FAIL=$FAIL"
} > "$REPORT"
cat "$REPORT"
[ "$FAIL" -eq 0 ] && exit 0
exit 1
