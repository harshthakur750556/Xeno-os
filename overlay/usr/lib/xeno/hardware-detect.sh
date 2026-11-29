#!/bin/bash
LOG="/var/log/xeno-hardware-detect.log"
exec > >(tee "$LOG") 2>&1
echo "=== Xeno OS Universal Hardware Detection ==="

# CPU Detection
if grep -qi "intel" /proc/cpuinfo; then
    echo "[CPU] Intel detected."
    systemctl start thermald 2>/dev/null || true
elif grep -qi "amd" /proc/cpuinfo; then
    echo "[CPU] AMD detected."
fi

# GPU Detection (NVIDIA, AMD, Intel)
GPU=$(lspci 2>/dev/null | grep -i "vga\|3d\|display" || echo "")
echo "[GPU] Detected: $GPU"
if echo "$GPU" | grep -qi "nvidia"; then
    echo "[GPU] NVIDIA detected."
elif echo "$GPU" | grep -qi "amd\|radeon"; then
    echo "[GPU] AMD Radeon detected. Built-in Mesa drivers active."
elif echo "$GPU" | grep -qi "intel"; then
    echo "[GPU] Intel Graphics detected. Built-in Mesa drivers active."
fi

# Laptop vs Desktop Check (Chassis Type)
CHASSIS=$(cat /sys/class/dmi/id/chassis_type 2>/dev/null || echo "0")
if [[ "$CHASSIS" == "8" || "$CHASSIS" == "9" || "$CHASSIS" == "10" || "$CHASSIS" == "31" ]]; then
    echo "[System] Laptop detected. Enabling power management..."
    systemctl start tlp 2>/dev/null || true
else
    echo "[System] Desktop PC detected. Keeping full power mode."
    systemctl stop tlp 2>/dev/null || true
fi

echo "=== Detection Complete ==="
