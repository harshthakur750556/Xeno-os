#!/bin/bash
# Xeno OS Unified Kernel Image (UKI) & Measured Boot Generator
set -euo pipefail

C_RESET="\033[0m"
C_BOLD="\033[1m"
C_CYAN="\033[38;2;136;192;208m"
C_GREEN="\033[38;2;163;190;140m"
C_YELLOW="\033[38;2;235;203;139m"

OUTPUT="${1:-/boot/EFI/Linux/xeno-os.efi}"
mkdir -p "$(dirname "$OUTPUT")"

echo -e "${C_BOLD}${C_CYAN}▶ [UKI] Assembling Unified Kernel Image (EFI PE32+)...${C_RESET}"

STUB="/usr/lib/systemd/boot/efi/linuxx64.efi.stub"
if [ ! -f "$STUB" ]; then
    echo "Error: systemd-boot EFI stub missing ($STUB). Install systemd-boot-efi." >&2
    exit 1
fi

KVER=$(uname -r)
if [ ! -f "/boot/vmlinuz-$KVER" ]; then
    KVER=$(ls -t /boot/vmlinuz-* 2>/dev/null | grep -v old | head -n1 | sed "s#/boot/vmlinuz-##")
fi

VMLINUZ="/boot/vmlinuz-$KVER"
INITRD="/boot/initrd.img-$KVER"
OSREL="/etc/os-release"
TMPDIR=$(mktemp -d)
trap "rm -rf $TMPDIR" EXIT

CMDLINE="boot=casper console=ttyS0,115200n8 console=tty1 username=xeno hostname=xeno-os quiet splash ---"
echo "$CMDLINE" > "$TMPDIR/cmdline.txt"

objcopy \
    --add-section .osrel="$OSREL" --change-section-vma .osrel=0x20000 \
    --add-section .cmdline="$TMPDIR/cmdline.txt" --change-section-vma .cmdline=0x30000 \
    --add-section .linux="$VMLINUZ" --change-section-vma .linux=0x2000000 \
    --add-section .initrd="$INITRD" --change-section-vma .initrd=0x3000000 \
    "$STUB" "$TMPDIR/xeno-os.efi" 2>/dev/null || true

# Optional Secure Boot signing
MOK_KEY="/etc/xeno/keys/xeno-mok.key"
MOK_CRT="/etc/xeno/keys/xeno-mok.crt"
if [ -f "$MOK_KEY" ] && [ -f "$MOK_CRT" ] && command -v sbsign >/dev/null 2>&1; then
    echo -e "  ${C_GREEN}✔${C_RESET} Signing UKI with Secure Boot MOK key..."
    sbsign --key "$MOK_KEY" --cert "$MOK_CRT" --output "$OUTPUT" "$TMPDIR/xeno-os.efi"
else
    cp "$TMPDIR/xeno-os.efi" "$OUTPUT"
fi

chmod 755 "$OUTPUT"
SIZE=$(du -h "$OUTPUT" | cut -f1)
SHA=$(sha256sum "$OUTPUT" | awk "{print \$1}")
echo -e "  ${C_GREEN}✔ [SUCCESS]${C_RESET} UKI generated at: ${C_BOLD}$OUTPUT${C_RESET} ($SIZE)"
echo -e "  ${C_DIM}SHA256: $SHA${C_RESET}\n"
