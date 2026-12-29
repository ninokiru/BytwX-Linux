#!/usr/bin/env bash
# BytwX Linux — QEMU boot smoke test (L1, software emulation; GitHub hosted
# runners have no KVM, so TCG is used — slower but real).
#
# Modes:
#   direct <iso> <log>  Extract kernel/initrd from the ISO (xorriso -osirrox)
#                       and boot with -kernel/-initrd/-append. Bypasses the
#                       bootloader entirely: this verifies kernel + live
#                       rootfs + systemd + getty, deterministically, without
#                       depending on isolinux/GRUB menu behavior in -nographic.
#   bios   <iso> <log>  Firmware-path boot (SeaBIOS + isolinux). Informational:
#                       a menu-wait in an invisible VGA console can stall it.
#   uefi   <iso> <log>  Firmware-path boot (OVMF + GRUB). Informational.
#
# Pass criteria (all modes): serial console shows a getty login prompt —
# proving kernel + initramfs + live rootfs mount + systemd multi-user.
# It does NOT prove desktop functionality.
set -uo pipefail

MODE="${1:?usage: boot-smoke.sh <direct|bios|uefi> <iso> <log-out>}"
ISO="${2:?usage: boot-smoke.sh <direct|bios|uefi> <iso> <log-out>}"
LOG="${3:-/tmp/serial-$MODE.log}"
TIMEOUT_SECS="${BOOT_TIMEOUT:-900}"

[ -f "$ISO" ] || { echo "ISO not found: $ISO" >&2; exit 2; }
command -v qemu-system-x86_64 >/dev/null || { echo "qemu-system-x86_64 missing" >&2; exit 2; }

# Comma quoted: shellcheck SC2054 flags commas inside unquoted words.
QEMU_ARGS=(qemu-system-x86_64 -m 2048 -accel "tcg,thread=multi" -nographic -no-reboot -monitor none -cdrom "$ISO")

case "$MODE" in
    direct)
        TMPDIR_BOOT=$(mktemp -d)
        xorriso -osirrox on -indev "$ISO" \
            -extract /live "$TMPDIR_BOOT" >/dev/null 2>&1
        KERNEL=$(find "$TMPDIR_BOOT" -name 'vmlinuz*' | head -1)
        INITRD=$(find "$TMPDIR_BOOT" -name 'initrd.img*' | head -1)
        [ -n "$KERNEL" ] && [ -n "$INITRD" ] || {
            echo "boot-smoke[direct]: cannot extract kernel/initrd from ISO" >&2
            exit 2; }
        echo "boot-smoke[direct]: kernel=$(basename "$KERNEL") initrd=$(basename "$INITRD")"
        # No `quiet`: serial must show the full boot for diagnosis.
        QEMU_ARGS+=(-kernel "$KERNEL" -initrd "$INITRD"
            -append "boot=live components hostname=bytwx username=bytwx console=ttyS0,115200 console=tty0")
        ;;
    bios)
        ;; # SeaBIOS + isolinux, default firmware
    uefi)
        OVMF=""
        for p in /usr/share/OVMF/OVMF_CODE.fd /usr/share/ovmf/OVMF.fd; do
            [ -f "$p" ] && OVMF="$p" && break
        done
        [ -n "$OVMF" ] || { echo "OVMF firmware not found (apt install ovmf)" >&2; exit 2; }
        QEMU_ARGS+=(-bios "$OVMF")
        ;;
    *) echo "unknown mode: $MODE" >&2; exit 2;;
esac

echo "boot-smoke[$MODE]: starting qemu (TCG), timeout ${TIMEOUT_SECS}s"
"${QEMU_ARGS[@]}" > "$LOG" 2>&1 &
QPID=$!

DEADLINE=$((SECONDS + TIMEOUT_SECS))
RESULT=""
while [ $SECONDS -lt $DEADLINE ]; do
    if ! kill -0 "$QPID" 2>/dev/null; then
        echo "boot-smoke[$MODE]: qemu exited early"
        break
    fi
    if grep -qE "bytwx@bytwx" "$LOG" 2>/dev/null; then
        RESULT="autologin shell reached"
        break
    fi
    if grep -q "Authentication failure" "$LOG" 2>/dev/null; then
        RESULT="autologin authentication failure"
        break
    fi
    sleep 5
done

kill "$QPID" 2>/dev/null || true
wait "$QPID" 2>/dev/null || true

echo "boot-smoke[$MODE]: --- last 30 serial lines ---"
tail -30 "$LOG" || true

# Diagnostic markers as annotations (cap: 10/step — emit last few only).
if [ "$RESULT" != "login prompt reached" ]; then
    tail -6 "$LOG" | sed 's/^/::warning::serial: /' || true
fi

if grep -qE "bytwx@bytwx" "$LOG"; then
    echo "boot-smoke[$MODE]: PASS — $RESULT"
    exit 0
fi

if grep -q "Authentication failure" "$LOG"; then
    echo "boot-smoke[$MODE]: FAIL — autologin authentication failure (live user missing/broken)"
    exit 4
fi

if grep -qiE "Welcome to Debian|Reached target|Starting Live" "$LOG"; then
    echo "boot-smoke[$MODE]: PARTIAL — systemd started but no autologin shell on serial"
    exit 3
fi

echo "boot-smoke[$MODE]: FAIL — no live-boot evidence within ${TIMEOUT_SECS}s"
exit 1
