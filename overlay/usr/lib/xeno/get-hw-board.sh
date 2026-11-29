#!/bin/bash
# Xeno OS Motherboard & Firmware Engine
if [ ! -f /proc/version ] && [ "$(id -u)" -eq 0 ]; then
    mount -t proc proc /proc 2>/dev/null || true
fi
if [ ! -d /sys/class ] && [ "$(id -u)" -eq 0 ]; then
    mount -t sysfs sysfs /sys 2>/dev/null || true
fi

BOARD_VENDOR=$(cat /sys/class/dmi/id/board_vendor 2>/dev/null || echo "")
BOARD_NAME=$(cat /sys/class/dmi/id/board_name 2>/dev/null || echo "")
BIOS_VER=$(cat /sys/class/dmi/id/bios_version 2>/dev/null || echo "")
BIOS_DATE=$(cat /sys/class/dmi/id/bios_date 2>/dev/null || echo "")

if [ -d /sys/firmware/efi ]; then
    BOOT_MODE="UEFI"
    if [ -f /sys/firmware/efi/efivars/SecureBoot-8be4df61-93ca-11d2-aa0d-00e098032b8c ] 2>/dev/null; then
        SB_FLAG=$(od -An -t u1 /sys/firmware/efi/efivars/SecureBoot-8be4df61-93ca-11d2-aa0d-00e098032b8c 2>/dev/null | awk "{print \$5}")
        [ "${SB_FLAG:-0}" = "1" ] && BOOT_MODE="UEFI (Secure Boot: Active)" || BOOT_MODE="UEFI (Secure Boot: Disabled)"
    fi
else
    BOOT_MODE="Legacy BIOS"
fi

if [ -n "$BOARD_VENDOR" ] && [ -n "$BOARD_NAME" ]; then
    echo "$BOARD_VENDOR $BOARD_NAME [$BOOT_MODE | BIOS: ${BIOS_VER:-N/A} (${BIOS_DATE:-N/A})]"
elif [ -n "$BIOS_VER" ]; then
    echo "Bare-Metal [$BOOT_MODE | BIOS $BIOS_VER ($BIOS_DATE)]"
else
    echo "Universal Platform [$BOOT_MODE]"
fi
