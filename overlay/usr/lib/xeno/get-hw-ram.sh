#!/bin/bash
# Xeno OS Physical Memory & Hardware RAM Engine
set -u

if [ ! -f /proc/meminfo ] && [ "$(id -u)" -eq 0 ]; then
    mount -t proc proc /proc 2>/dev/null || true
fi

MEM_TOTAL_KB=$(awk '/^MemTotal:/ {print $2; exit}' /proc/meminfo 2>/dev/null || echo "0")
MEM_TOTAL_KB="${MEM_TOTAL_KB:-0}"

DMI_MEM=$(dmidecode -t memory 2>/dev/null || true)
TOTAL_SLOTS=$(printf '%s\n' "$DMI_MEM" | grep -c "Memory Device" | tr -d "[:space:]" || echo "0")
INSTALLED_MODULES=$(printf '%s\n' "$DMI_MEM" | grep -cE "^\s*Size:\s+[0-9]+" | tr -d "[:space:]" || echo "0")
MEM_TYPE=$(printf '%s\n' "$DMI_MEM" | grep -m1 "Type: DDR" | awk '{print $2}' || echo "")
MEM_SPEED=$(printf '%s\n' "$DMI_MEM" | grep -m1 -E "Speed:\s+[0-9]+" | awk '{$1=""; print $0}' | sed 's/^ //' || echo "")

# Compute exact physical capacity from DMI when available
DMI_MB=$(printf '%s\n' "$DMI_MEM" | awk '/^\s*Size:\s+[0-9]+/ {
    val=$2; unit=$3;
    if (unit ~ /^GB|GiB/) sum += val * 1024;
    else if (unit ~ /^MB|MiB/) sum += val;
} END {print int(sum)}')

if [ "$MEM_TOTAL_KB" -gt 0 ]; then
    MEM_GIB=$(awk -v kb="$MEM_TOTAL_KB" 'BEGIN { printf "%.2f", kb / 1048576 }')
    if [ "${DMI_MB:-0}" -gt 0 ]; then
        PHYS_GB=$(awk -v mb="$DMI_MB" 'BEGIN { printf "%.2f GB", mb / 1024 }')
    else
        PHYS_GB="${MEM_GIB} GiB"
    fi

    if [ -n "$MEM_TYPE" ] && [ -n "$MEM_SPEED" ]; then
        echo "$PHYS_GB ($MEM_GIB GiB Usable | $MEM_TYPE @ $MEM_SPEED)"
    elif [ "${TOTAL_SLOTS:-0}" -gt 0 ] 2>/dev/null && [ "${INSTALLED_MODULES:-0}" -gt 0 ] 2>/dev/null; then
        echo "$PHYS_GB ($MEM_GIB GiB Usable | $INSTALLED_MODULES/$TOTAL_SLOTS Slots)"
    else
        echo "$PHYS_GB Usable Memory"
    fi
else
    echo "Unavailable (/proc/meminfo unreadable)"
fi
