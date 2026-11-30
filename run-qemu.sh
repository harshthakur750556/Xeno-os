#!/bin/bash
WS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_VER=$(grep '^ACTIVE_VERSION=' "$WS_DIR/iso/version.txt" 2>/dev/null | cut -d'=' -f2 | tr -d '[:space:]')
if [ -z "$BUILD_VER" ]; then
    BUILD_VER=$(grep -v '^#' "$WS_DIR/iso/version.txt" 2>/dev/null | head -n1 | tr -d '[:space:]')
fi
[ -z "$BUILD_VER" ] && BUILD_VER="10.0-beta"
ISO_PATH=""
CANDIDATE_PATHS=(
    "$WS_DIR/iso/output/BETA VERSION/xeno_os-${BUILD_VER}.iso"
    "$WS_DIR/iso/output/BETA VERSION/xeno_os-${BUILD_VER}-beta.iso"
    "$WS_DIR/iso/output/ALPHA VERSION/xeno_os-${BUILD_VER}-alpha.iso"
    "$WS_DIR/iso/output/ALPHA VERSION/xeno_os-${BUILD_VER}.iso"
    "$WS_DIR/iso/output/xeno_os-${BUILD_VER}.iso"
    "$WS_DIR/iso/output/xeno_os-${BUILD_VER}-beta.iso"
    "$WS_DIR/iso/output/xeno_os-${BUILD_VER}-alpha.iso"
)

for p in "${CANDIDATE_PATHS[@]}"; do
    if [ -f "$p" ]; then
        ISO_PATH="$p"
        break
    fi
done

if [ -z "$ISO_PATH" ] || [ ! -f "$ISO_PATH" ]; then
    LATEST_ISO=$(ls "$WS_DIR/iso/output"/ALPHA\ VERSION/xeno_os-*.iso "$WS_DIR/iso/output"/BETA\ VERSION/xeno_os-*.iso "$WS_DIR/iso/output"/xeno_os-*.iso 2>/dev/null | tail -n 1 || true)
    if [ -n "$LATEST_ISO" ]; then
        ISO_PATH="$LATEST_ISO"
    fi
fi

if [ -z "$ISO_PATH" ] || [ ! -f "$ISO_PATH" ]; then
    echo "ERROR: No Xeno OS ISO found in $WS_DIR/iso/output/." >&2
    echo "Download latest cloud artifact via: gh run download -R harshthakur750556/Xeno-os -n xeno-os-${BUILD_VER}-iso -D \"$WS_DIR/iso/output/BETA VERSION\"" >&2
    exit 1
fi

if ! command -v qemu-system-x86_64 >/dev/null 2>&1; then
    echo "ERROR: qemu-system-x86_64 not installed. Install with: sudo apt-get install -y qemu-system-x86" >&2
    exit 1
fi

# Auto-detect KVM acceleration and safe guest RAM budget
ACCEL_ARGS=(-cpu max)
if [ -r /dev/kvm ] && [ -w /dev/kvm ]; then
    ACCEL_ARGS=(-enable-kvm -cpu host)
fi

AVAIL_MB=$(awk '/MemAvailable/ {printf "%d", $2/1024}' /proc/meminfo 2>/dev/null || echo 2048)
QEMU_MEM="${XENO_QEMU_MEM:-}"
if [ -z "$QEMU_MEM" ]; then
    if [ "$AVAIL_MB" -ge 5120 ]; then
        QEMU_MEM=4096
    elif [ "$AVAIL_MB" -ge 3072 ]; then
        QEMU_MEM=2048
    else
        QEMU_MEM=1536
    fi
fi
QEMU_SMP="${XENO_QEMU_SMP:-2}"

OVMF_BIOS=""
for p in /usr/share/OVMF/OVMF_CODE.fd /usr/share/ovmf/OVMF.fd /usr/share/qemu/OVMF.fd /usr/share/edk2-ovmf/x64/OVMF.fd; do
    if [ -f "$p" ]; then
        OVMF_BIOS="$p"
        break
    fi
done

BIOS_ARGS=()
if [ -n "$OVMF_BIOS" ]; then
    BIOS_ARGS+=("-bios" "$OVMF_BIOS")
fi

MODE="auto"
for arg in "$@"; do
    case "$arg" in
        --gui|-g) MODE="gui" ;;
        --nographic|-n|--terminal|-t) MODE="nographic" ;;
    esac
done

if [ "$MODE" = "auto" ]; then
    if [ -n "${DISPLAY:-}" ] || [ -n "${WAYLAND_DISPLAY:-}" ]; then
        MODE="gui"
    else
        MODE="nographic"
    fi
fi

echo "Booting ISO in QEMU ($MODE mode, ${QEMU_MEM}MiB RAM, ${QEMU_SMP} vCPU): $ISO_PATH"

if [ "$MODE" = "gui" ]; then
    # Graphical window mode (renders Wayland/Hyprland GUI on screen)
    exec qemu-system-x86_64 \
      -m "$QEMU_MEM" \
      -smp "$QEMU_SMP" \
      "${ACCEL_ARGS[@]}" \
      "${BIOS_ARGS[@]}" \
      -vga virtio \
      -usb -device usb-tablet \
      -cdrom "$ISO_PATH" \
      -boot d
else
    # Terminal serial mode (headless interactive stdio)
    echo "Note: Running in headless terminal mode. Exit QEMU with Ctrl+A then X."
    exec qemu-system-x86_64 \
      -m "$QEMU_MEM" \
      -smp "$QEMU_SMP" \
      "${ACCEL_ARGS[@]}" \
      "${BIOS_ARGS[@]}" \
      -cdrom "$ISO_PATH" \
      -boot d \
      -nographic \
      -serial mon:stdio \
      -no-reboot
fi


