#!/bin/bash
# Xeno OS — Reproducible Ubuntu 24.04 (noble) + Kali Security RootFS Bootstrapper
# Supports XENO_SECURITY_PROFILE=minimal|kali-standard|kali-full
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: run as root (sudo bash scripts/bootstrap-rootfs.sh)" >&2
    exit 1
fi

WS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_ROOTFS="${1:-$WS_DIR/rootfs-clean}"
MIRROR="${UBUNTU_MIRROR:-http://archive.ubuntu.com/ubuntu}"
SEC_PROFILE="${XENO_SECURITY_PROFILE:-kali-standard}"

if ! command -v debootstrap >/dev/null 2>&1; then
    echo "ERROR: debootstrap not installed. Run: sudo apt-get install -y debootstrap" >&2
    exit 1
fi

if [ -d "$TARGET_ROOTFS/usr" ]; then
    echo "ERROR: Target rootfs already populated at $TARGET_ROOTFS. Refusing to overwrite." >&2
    exit 1
fi

echo "=== Bootstrapping Ubuntu 24.04 (noble) [$SEC_PROFILE] into $TARGET_ROOTFS ==="
mkdir -p "$TARGET_ROOTFS"
debootstrap --arch=amd64 --variant=minbase noble "$TARGET_ROOTFS" "$MIRROR"

# shellcheck source=/dev/null
source "$WS_DIR/scripts/lib-chroot.sh"
xeno_chroot_mount "$TARGET_ROOTFS"
trap 'xeno_chroot_umount "$TARGET_ROOTFS"' EXIT

cat > "$TARGET_ROOTFS/etc/apt/sources.list" << EOF
deb $MIRROR noble main restricted universe multiverse
deb $MIRROR noble-updates main restricted universe multiverse
deb http://security.ubuntu.com/ubuntu noble-security main restricted universe multiverse
EOF

# Configure Kali Rolling pinned at Priority 100 (opt-in / non-breaking)
mkdir -p "$TARGET_ROOTFS/etc/apt/preferences.d" "$TARGET_ROOTFS/etc/apt/sources.list.d" "$TARGET_ROOTFS/etc/apt/keyrings"
if [ -f "$WS_DIR/overlay/etc/apt/keyrings/kali-archive-keyring.gpg" ]; then
    cp -f "$WS_DIR/overlay/etc/apt/keyrings/kali-archive-keyring.gpg" "$TARGET_ROOTFS/etc/apt/keyrings/"
else
    curl -fsSL https://archive.kali.org/archive-key.asc | gpg --dearmor -o "$TARGET_ROOTFS/etc/apt/keyrings/kali-archive-keyring.gpg" || true
fi
cat > "$TARGET_ROOTFS/etc/apt/preferences.d/kali-pinning" << 'EOF'
Package: *
Pin: release o=Kali
Pin-Priority: 100
EOF
cat > "$TARGET_ROOTFS/etc/apt/sources.list.d/kali-rolling.list" << 'EOF'
deb [signed-by=/etc/apt/keyrings/kali-archive-keyring.gpg] http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware
EOF

chroot "$TARGET_ROOTFS" /bin/bash -s "$SEC_PROFILE" << 'EOF'
set -euo pipefail
SEC_PROFILE="$1"
export DEBIAN_FRONTEND=noninteractive
dpkg --add-architecture i386 || true
apt-get update

# 1. Core System, Live Casper, Wayland/Hyprland Desktop & Hardware
apt-get install -y --no-install-recommends \
    systemd systemd-sysv dbus udev kmod sudo curl wget ca-certificates gnupg jq locales zstd \
    network-manager wpasupplicant wireless-tools iw rfkill iproute2 iptables dnsutils \
    casper systemd-zram-generator grub-pc-bin grub-efi-amd64-bin initramfs-tools \
    kitty waybar wofi mako-notifier swaybg thunar micro btop fastfetch \
    bubblewrap python3 python3-pip flatpak podman distrobox uidmap slirp4netns fuse-overlayfs \
    wine wine64 winetricks fonts-wine cabextract mesa-vulkan-drivers vulkan-tools || true

# Install Hyprland (from noble or PPA if configured)
apt-get install -y --no-install-recommends hyprland xwayland xdg-desktop-portal-hyprland polkit-kde-agent-1 2>/dev/null || true

# 2. Cybersecurity & Pentesting Profiles
# Note: Use native Ubuntu 24.04 packages + --no-upgrade pure-data Kali packages so
# kali-rolling's newer libc6/base-files never conflicts with Ubuntu noble usrmerge.
# Full binary Kali metapackages run cleanly isolated via Distrobox (xeno-sec kali-shell).
if [ "$SEC_PROFILE" = "minimal" ]; then
    apt-get install -y --no-install-recommends aircrack-ng nmap tcpdump macchanger tor proxychains4 || true
elif [ "$SEC_PROFILE" = "kali-standard" ]; then
    apt-get install -y --no-install-recommends \
        aircrack-ng wireshark tshark nmap masscan arp-scan netdiscover tcpdump socat netcat-openbsd \
        hydra john hashcat sqlmap nikto gobuster ffuf bettercap macchanger tor proxychains4 \
        hcxdumptool hcxtools reaver wifite binwalk libimage-exiftool-perl steghide radare2 sleuthkit gdb mitmproxy yara p7zip-full || true
    apt-get install -y --no-upgrade --no-install-recommends libxml2-utils exploitdb 2>/dev/null || true
    TMP_WL=$(mktemp -d)
    if (cd "$TMP_WL" && apt-get download wordlists >/dev/null 2>&1); then
        dpkg-deb -x "$TMP_WL"/wordlists_*.deb "$TMP_WL/ext"
        mkdir -p /usr/share/wordlists
        [ -d "$TMP_WL/ext/usr/share/wordlists" ] && cp -r "$TMP_WL/ext/usr/share/wordlists/." /usr/share/wordlists/
        [ -f /usr/share/wordlists/rockyou.txt.gz ] && gzip -dfk /usr/share/wordlists/rockyou.txt.gz || true
    fi
    rm -rf "$TMP_WL"
elif [ "$SEC_PROFILE" = "kali-full" ]; then
    apt-get install -y --no-install-recommends \
        aircrack-ng wireshark tshark nmap masscan arp-scan netdiscover tcpdump socat netcat-openbsd \
        hydra john hashcat sqlmap nikto gobuster ffuf bettercap macchanger tor proxychains4 \
        hcxdumptool hcxtools reaver wifite binwalk libimage-exiftool-perl steghide radare2 sleuthkit gdb mitmproxy yara p7zip-full || true
    apt-get install -y --no-upgrade --no-install-recommends libxml2-utils exploitdb 2>/dev/null || true
    TMP_WL=$(mktemp -d)
    if (cd "$TMP_WL" && apt-get download wordlists >/dev/null 2>&1); then
        dpkg-deb -x "$TMP_WL"/wordlists_*.deb "$TMP_WL/ext"
        mkdir -p /usr/share/wordlists
        [ -d "$TMP_WL/ext/usr/share/wordlists" ] && cp -r "$TMP_WL/ext/usr/share/wordlists/." /usr/share/wordlists/
        [ -f /usr/share/wordlists/rockyou.txt.gz ] && gzip -dfk /usr/share/wordlists/rockyou.txt.gz || true
    fi
    rm -rf "$TMP_WL"
fi

locale-gen en_US.UTF-8
id -u xeno >/dev/null 2>&1 || useradd -m -s /bin/bash -G sudo,audio,video,plugdev,netdev,input,render,wireshark xeno || \
    useradd -m -s /bin/bash -G sudo,audio,video,plugdev,netdev,input,render xeno
echo "xeno-os" > /etc/hostname
apt-get clean
EOF

echo "✓ Clean noble rootfs [$SEC_PROFILE] bootstrapped at $TARGET_ROOTFS"
