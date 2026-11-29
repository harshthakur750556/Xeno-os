#!/bin/bash
# Xeno OS — Sync Tracked Overlay & Custom Stack into Target RootFS
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: run as root" >&2
    exit 1
fi

WS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOTFS="${XENO_ROOTFS:-$WS_DIR/rootfs}"
OVERLAY="$WS_DIR/overlay"

if [ ! -d "$ROOTFS/usr" ]; then
    echo "ERROR: Invalid target rootfs: $ROOTFS" >&2
    exit 1
fi

if [ -d "$OVERLAY" ]; then
    echo "Applying tracked overlay/ -> $ROOTFS..."
    rsync -a "$OVERLAY/" "$ROOTFS/"
fi

# Ensure os-release symlink points to /usr/lib/os-release
if [ -f "$ROOTFS/usr/lib/os-release" ]; then
    ln -sfn ../usr/lib/os-release "$ROOTFS/etc/os-release"
fi

# Sync desktop assets & canonical shell
mkdir -p "$ROOTFS/usr/lib/xeno/shell" "$ROOTFS/home/xeno/desktop" "$ROOTFS/etc/skel/desktop"
rsync -a --delete --exclude='node_modules/' --exclude='__pycache__' "$WS_DIR/desktop/" "$ROOTFS/home/xeno/desktop/"
rsync -a --delete --exclude='node_modules/' --exclude='__pycache__' "$WS_DIR/desktop/" "$ROOTFS/etc/skel/desktop/"
rsync -a --delete --exclude='__pycache__' "$WS_DIR/desktop/shell/" "$ROOTFS/usr/lib/xeno/shell/"

# Deploy unified Python engine
if [ -f "$WS_DIR/scripts/xeno-reaper.py" ]; then
    install -m 0755 "$WS_DIR/scripts/xeno-reaper.py" "$ROOTFS/usr/bin/xeno-reaper"
fi

# Provision Bun runtime if missing in target rootfs (CI runners pre-install bun via setup-bun)
if [ ! -x "$ROOTFS/usr/local/bin/bun" ] && command -v bun >/dev/null 2>&1; then
    mkdir -p "$ROOTFS/usr/local/bin"
    install -m 0755 "$(command -v bun)" "$ROOTFS/usr/local/bin/bun"
    ln -sf bun "$ROOTFS/usr/local/bin/bunx"
fi

# Ensure permissions on custom executables & systemd units
chmod 755 "$ROOTFS"/usr/bin/xeno-* 2>/dev/null || true
chmod 755 "$ROOTFS"/usr/lib/xeno/*.sh 2>/dev/null || true
chown 0:0 "$ROOTFS" "$ROOTFS/etc" "$ROOTFS/var" "$ROOTFS/var/lib" "$ROOTFS/usr" 2>/dev/null || true
chown -R 1000:1000 "$ROOTFS/home/xeno" "$ROOTFS/etc/skel/desktop" 2>/dev/null || true

# Enable Xeno systemd units inside rootfs
mkdir -p "$ROOTFS/etc/systemd/system/multi-user.target.wants" "$ROOTFS/etc/systemd/system/timers.target.wants"
for svc in xeno-autotune.service xeno-hardware-detect.service; do
    [ -f "$ROOTFS/etc/systemd/system/$svc" ] && ln -sf "/etc/systemd/system/$svc" "$ROOTFS/etc/systemd/system/multi-user.target.wants/$svc"
done
for tmr in xeno-health.timer xeno-kernel-update.timer xeno-self-heal.timer; do
    [ -f "$ROOTFS/etc/systemd/system/$tmr" ] && ln -sf "/etc/systemd/system/$tmr" "$ROOTFS/etc/systemd/system/timers.target.wants/$tmr"
done

echo "✓ Overlay & Xeno custom stack synced cleanly to $ROOTFS"
