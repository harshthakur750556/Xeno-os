#!/bin/bash
# Optional out-of-tree Wi-Fi injection drivers (Realtek USB family: rtl8812au).
# Run inside a booted Xeno system or against a target XENO_ROOTFS with matching kernel headers.
set -euo pipefail

WS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOTFS="${XENO_ROOTFS:-}"
TARGET_ROOT="${ROOTFS:-/}"

echo "═══════════════════════════════════════════════════"
echo "  Xeno OS — OOT Wi-Fi Injection Drivers (rtl8812au)"
echo "═══════════════════════════════════════════════════"

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: run as root" >&2
    exit 1
fi

export DEBIAN_FRONTEND=noninteractive

if [ "$TARGET_ROOT" != "/" ]; then
    # shellcheck source=/dev/null
    source "$WS_DIR/scripts/lib-chroot.sh"
    xeno_chroot_mount "$TARGET_ROOT"
    trap 'xeno_chroot_umount "$TARGET_ROOT"' EXIT
fi

chroot_or_host() {
    if [ "$TARGET_ROOT" = "/" ]; then
        "$@"
    else
        chroot "$TARGET_ROOT" "$@"
    fi
}

# Detect target kernel version first
if [ "$TARGET_ROOT" != "/" ]; then
    KVER=$(ls "$TARGET_ROOT/lib/modules" 2>/dev/null | grep -v dpkg-new | grep xeno | sort -V | tail -1 || true)
    [ -z "$KVER" ] && KVER=$(ls "$TARGET_ROOT/lib/modules" 2>/dev/null | grep -v dpkg-new | sort -V | tail -1 || true)
else
    KVER=$(uname -r)
fi

has_target_headers() {
    [ -n "$KVER" ] || return 1
    if [ "$TARGET_ROOT" = "/" ]; then
        [ -d "/lib/modules/$KVER/build" ]
    else
        chroot "$TARGET_ROOT" test -d "/lib/modules/$KVER/build" || [ -d "$TARGET_ROOT/usr/src/linux-headers-$KVER" ]
    fi
}

NEED_APT=0
for tool in make gcc bc; do
    chroot_or_host sh -c "command -v $tool >/dev/null 2>&1" || NEED_APT=1
done
has_target_headers || NEED_APT=1

if [ "$NEED_APT" -eq 1 ]; then
    chroot_or_host apt-get update
    chroot_or_host apt-get install -y --no-install-recommends dkms build-essential git bc || true
    if [ -n "$KVER" ] && ! has_target_headers; then
        chroot_or_host apt-get install -y --no-install-recommends "linux-headers-$KVER" 2>/dev/null || \
            chroot_or_host apt-get install -y --no-install-recommends linux-headers-generic 2>/dev/null || true
    fi
    chroot_or_host apt-get clean || true
fi

# Persistent driver source download store
DRIVER_SRC_CACHE="$WS_DIR/cache/downloads/drivers/rtl8812au"
mkdir -p "$(dirname "$DRIVER_SRC_CACHE")"

if [ -d "$DRIVER_SRC_CACHE/.git" ]; then
    echo "Using cached rtl8812au driver repository in $DRIVER_SRC_CACHE"
    git -C "$DRIVER_SRC_CACHE" pull --ff-only 2>/dev/null || true
else
    echo "Cloning rtl8812au driver into persistent cache ($DRIVER_SRC_CACHE)..."
    git clone --depth=1 https://github.com/aircrack-ng/rtl8812au.git "$DRIVER_SRC_CACHE" 2>/dev/null || true
fi

if [ "$TARGET_ROOT" != "/" ]; then
    echo "Building OOT Wi-Fi driver inside ROOTFS chroot for $KVER..."
    BUILD="$TARGET_ROOT/tmp/xeno-oot-wifi"
    rm -rf "$BUILD"
    mkdir -p "$BUILD"
    if [ -d "$DRIVER_SRC_CACHE" ]; then
        cp -r "$DRIVER_SRC_CACHE" "$BUILD/rtl8812au"
        if [ -n "$KVER" ] && { chroot "$TARGET_ROOT" test -d "/lib/modules/$KVER/build" || [ -d "$TARGET_ROOT/usr/src/linux-headers-$KVER" ]; }; then
            KSRC_DIR="/lib/modules/$KVER/build"
            chroot "$TARGET_ROOT" test -d "$KSRC_DIR" || KSRC_DIR="/usr/src/linux-headers-$KVER"
            chroot "$TARGET_ROOT" bash -c "cd /tmp/xeno-oot-wifi/rtl8812au && make KVER=$KVER KSRC=$KSRC_DIR -j\$(nproc) && make KVER=$KVER KSRC=$KSRC_DIR install && depmod -a $KVER" || echo "WARNING: OOT wifi build failed, continuing..."
        else
            echo "Skipping OOT WiFi build (no headers directory found for $KVER inside rootfs)."
        fi
    else
        echo "WARNING: No rtl8812au source available. Skipping OOT WiFi build."
    fi
    rm -rf "$BUILD"
else
    BUILD=/tmp/xeno-oot-wifi
    rm -rf "$BUILD"
    mkdir -p "$BUILD"
    if [ -d "$DRIVER_SRC_CACHE" ]; then
        cp -r "$DRIVER_SRC_CACHE" "$BUILD/rtl8812au"
        cd "$BUILD/rtl8812au"
        if command -v dkms >/dev/null 2>&1; then
            make dkms_install || { make -j"$(nproc)" && make install; }
        else
            make -j"$(nproc)"
            make install
        fi
        depmod -a "$KVER" 2>/dev/null || true
    fi
    rm -rf "$BUILD"
fi

echo "✓ OOT driver step complete. Check: modinfo 88XXau || lsmod | grep 88XXau"
echo "  Monitor helper: sudo xeno-wifi-monitor doctor"
