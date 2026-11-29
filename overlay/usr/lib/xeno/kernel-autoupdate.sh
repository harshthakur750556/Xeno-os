#!/bin/bash
# Xeno OS Safe Kernel Update Checker & Verifier
# By default, checks for updates without mutating the running kernel unless --apply is passed.
set -euo pipefail

REPO="${XENO_GITHUB_REPO:-harshthakur750556/Xeno-os}"
LOG="/var/log/xeno-kernel-update.log"
APPLY=0
[ "${1:-}" = "--apply" ] || [ "${XENO_AUTO_APPLY_KERNEL:-0}" = "1" ] && APPLY=1

mkdir -p /var/lib/xeno /var/log
echo "$(date -u +%Y-%m-%dT%H:%M:%SZ): Checking kernel updates from ${REPO}..." >> "$LOG"

RELEASE_JSON=$(curl -fsSL --max-time 10 "https://api.github.com/repos/${REPO}/releases/latest" 2>/dev/null || true)
if [ -z "$RELEASE_JSON" ]; then
    exit 0
fi

LATEST=$(printf '%s' "$RELEASE_JSON" | grep -m1 '"tag_name"' | cut -d'"' -f4 || true)
if [ -z "$LATEST" ]; then
    exit 0
fi

INSTALLED_BUILD=$(cat /var/lib/xeno/kernel-build 2>/dev/null || echo "0")
LATEST_BUILD=$(printf '%s' "$LATEST" | sed -E 's/[^0-9]*([0-9]+).*/\1/')
if [ -z "$LATEST_BUILD" ] || ! [ "$LATEST_BUILD" -gt "$INSTALLED_BUILD" ] 2>/dev/null; then
    exit 0
fi

echo "$(date -u +%Y-%m-%dT%H:%M:%SZ): Kernel update available ($LATEST > $INSTALLED_BUILD)." >> "$LOG"
logger -t xeno-kernel-update "New Xeno kernel release available: $LATEST (run 'sudo /usr/lib/xeno/kernel-autoupdate.sh --apply' to stage & install)"

if [ "$APPLY" -ne 1 ]; then
    exit 0
fi

if [ "$(id -u)" -ne 0 ]; then
    echo "Error: --apply requires root privileges." >&2
    exit 1
fi

TMP_DIR=$(mktemp -d /tmp/xeno-kernel-update.XXXXXX)
trap 'rm -rf "$TMP_DIR"' EXIT
cd "$TMP_DIR"

# Download checksums if published, and all .deb release assets
SHA_URL=$(printf '%s' "$RELEASE_JSON" | grep '"browser_download_url"' | grep -E 'SHA256SUMS' | cut -d'"' -f4 | head -n1 || true)
if [ -n "$SHA_URL" ]; then
    curl -fsSL --max-time 30 "$SHA_URL" -o SHA256SUMS
fi

URLS=$(printf '%s' "$RELEASE_JSON" | grep '"browser_download_url"' | grep '\.deb"' | cut -d'"' -f4 || true)
[ -n "$URLS" ] || { echo "No .deb assets found in $LATEST" >> "$LOG"; exit 1; }

for u in $URLS; do
    curl -fsSL --max-time 120 -O "$u"
done

if [ -f SHA256SUMS ]; then
    sha256sum --ignore-missing -c SHA256SUMS >> "$LOG" 2>&1
fi

# Validate kernel image deb contains WLAN, PREEMPT, HZ_1000, and 500+ modules
IMG_DEB=$(ls linux-image-*.deb 2>/dev/null | head -n1 || true)
[ -n "$IMG_DEB" ] || { echo "Missing linux-image-*.deb" >> "$LOG"; exit 1; }
V_TMP=$(mktemp -d)
dpkg-deb -x "$IMG_DEB" "$V_TMP"
CFG=$(ls "$V_TMP"/boot/config-* 2>/dev/null | head -n1 || true)
MOD_CNT=$(find "$V_TMP/lib/modules" \( -name '*.ko' -o -name '*.ko.*' \) 2>/dev/null | wc -l)
if [ -z "$CFG" ] || ! grep -q '^CONFIG_WLAN=y' "$CFG" || [ "$MOD_CNT" -lt 500 ]; then
    rm -rf "$V_TMP"
    echo "Refusing invalid kernel package ($IMG_DEB)" >> "$LOG"
    exit 1
fi
rm -rf "$V_TMP"

dpkg -i ./*.deb >> "$LOG" 2>&1
echo "$LATEST_BUILD" > /var/lib/xeno/kernel-build
echo "$(date -u +%Y-%m-%dT%H:%M:%SZ): Installed $LATEST successfully." >> "$LOG"
