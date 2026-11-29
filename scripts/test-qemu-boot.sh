#!/bin/bash
# Xeno OS — Headless QEMU Live ISO Smoke Verification Script
set -euo pipefail

WS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ISO_PATH="${1:-$WS_DIR/iso/output/BETA VERSION/xeno_os-10.0-beta.iso}"
TIMEOUT_SECS="${XENO_QEMU_TIMEOUT:-120}"

if [ ! -f "$ISO_PATH" ]; then
    echo "ERROR: ISO not found at $ISO_PATH" >&2
    exit 1
fi

if ! command -v qemu-system-x86_64 >/dev/null 2>&1; then
    echo "ERROR: qemu-system-x86_64 not installed. Install qemu-system-x86." >&2
    exit 1
fi

# Verify ISO is not truncated before booting
if command -v isoinfo >/dev/null 2>&1; then
    VOL_BLOCKS=$(isoinfo -d -i "$ISO_PATH" | awk -F: '/Volume size is:/ {gsub(/[^0-9]/,"",$2); print $2}')
    ACTUAL_BYTES=$(stat -c%s "$ISO_PATH")
    EXPECTED_BYTES=$(( VOL_BLOCKS * 2048 ))
    if [ "$ACTUAL_BYTES" -lt "$EXPECTED_BYTES" ]; then
        echo "ERROR: ISO is truncated ($ACTUAL_BYTES < $EXPECTED_BYTES bytes). Rebuild ISO first." >&2
        exit 1
    fi
fi

LOG_FILE=$(mktemp /tmp/xeno-qemu-boot.XXXXXX.log)
trap 'rm -f "$LOG_FILE"' EXIT

ACCEL_ARG=()
if [ -r /dev/kvm ] && [ -w /dev/kvm ]; then
    ACCEL_ARG=(-enable-kvm -cpu host)
else
    ACCEL_ARG=(-cpu max)
fi

echo "Booting $ISO_PATH in headless QEMU (timeout: ${TIMEOUT_SECS}s)..."
timeout "$TIMEOUT_SECS" qemu-system-x86_64 \
    "${ACCEL_ARG[@]}" \
    -m 2048 -smp 2 \
    -cdrom "$ISO_PATH" \
    -nographic \
    -serial file:"$LOG_FILE" \
    -monitor none \
    -no-reboot || true

echo "=== Serial Log Tail ==="
tail -n 30 "$LOG_FILE" || true

if grep -qE 'xeno-os login:|xeno@xeno-os|Starting Xeno OS graphical session' "$LOG_FILE"; then
    echo "✓ QEMU boot smoke check PASSED (reached login/session handoff)."
    exit 0
else
    echo "✖ QEMU boot smoke check FAILED (did not observe login/session handoff)." >&2
    exit 1
fi
