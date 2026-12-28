#!/usr/bin/env bash
# BytwX Linux — QEMU boot smoke test (L1, software emulation; GitHub hosted
# runners have no KVM, so TCG is used — slower but real).
#
# Usage: ./scripts/boot-smoke.sh <bios|uefi> <iso> <log-out>
#
# Pass criteria: the serial console shows the live system reaching a getty
# login prompt ("login:") — which proves kernel + initramfs + live rootfs
# mount + systemd multi-user. It does NOT prove desktop functionality.
set -uo pipefail

MODE="${1:?usage: boot-smoke.sh <bios|uefi> <iso> <log-out>}"
ISO="${2:?usage: boot-smoke.sh <bios|uefi> <iso> <log-out>}"
LOG="${3:-/tmp/serial-$MODE.log}"
TIMEOUT_SECS="${BOOT_TIMEOUT:-600}"

[ -f "$ISO" ] || { echo "ISO not found: $ISO" >&2; exit 2; }
command -v qemu-system-x86_64 >/dev/null || { echo "qemu-system-x86_64 missing" >&2; exit 2; }

QEMU_ARGS=(qemu-system-x86_64
    -m 2048
    -accel tcg,thread=multi
    -nographic
    -no-reboot
    -monitor none
    -cdrom "$ISO")

if [ "$MODE" = "uefi" ]; then
    OVMF=""
    for p in /usr/share/OVMF/OVMF_CODE.fd /usr/share/ovmf/OVMF.fd; do
        [ -f "$p" ] && OVMF="$p" && break
    done
    [ -n "$OVMF" ] || { echo "OVMF firmware not found (apt install ovmf)" >&2; exit 2; }
    QEMU_ARGS+=(-bios "$OVMF")
fi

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
    if grep -qE "login:" "$LOG" 2>/dev/null; then
        RESULT="login prompt reached"
        break
    fi
    sleep 5
done

kill "$QPID" 2>/dev/null || true
wait "$QPID" 2>/dev/null || true

echo "boot-smoke[$MODE]: --- last 30 serial lines ---"
tail -30 "$LOG" || true

if grep -qE "login:" "$LOG"; then
    echo "boot-smoke[$MODE]: PASS — $RESULT"
    exit 0
fi

if grep -qiE "Welcome to Debian|Reached target" "$LOG"; then
    echo "boot-smoke[$MODE]: PARTIAL — systemd started but no getty on serial"
    exit 3
fi

echo "boot-smoke[$MODE]: FAIL — no live-boot evidence within ${TIMEOUT_SECS}s"
exit 1
