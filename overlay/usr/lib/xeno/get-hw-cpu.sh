#!/bin/bash
# Xeno OS Processor & Micro-Architecture Engine
if [ ! -f /proc/cpuinfo ] && [ "$(id -u)" -eq 0 ]; then
    mount -t proc proc /proc 2>/dev/null || true
fi
MODEL=$(grep -m1 "model name" /proc/cpuinfo 2>/dev/null | cut -d: -f2 | sed "s/^ //" || echo "")
CORES=$(grep -c "^processor" /proc/cpuinfo 2>/dev/null || echo "1")
MHZ=$(grep -m1 "cpu MHz" /proc/cpuinfo 2>/dev/null | cut -d: -f2 | awk "{printf \"%.0f\", \$1}" || echo "")

if [ -n "$MODEL" ]; then
    if [ -n "$MHZ" ]; then
        echo "$MODEL (${CORES} Logical Cores @ ${MHZ} MHz)"
    else
        echo "$MODEL (${CORES} Cores)"
    fi
else
    echo "x86_64 Processor (${CORES} Cores)"
fi
