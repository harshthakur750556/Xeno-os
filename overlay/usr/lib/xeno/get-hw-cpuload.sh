#!/bin/bash
# Xeno OS Real-Time CPU Load Gauge Engine
set -u
if [ ! -f /proc/stat ] && [ "$(id -u)" -eq 0 ]; then
    mount -t proc proc /proc 2>/dev/null || true
fi

# Determine CPU core count
CORES=$(grep -c '^processor' /proc/cpuinfo 2>/dev/null || echo 1)
[ "$CORES" -lt 1 ] 2>/dev/null && CORES=1

# Read 1-minute load average from /proc/loadavg
LOAD1=$(awk '{print $1}' /proc/loadavg 2>/dev/null || echo "0.20")

# Compute normalized load percentage
PCT=$(awk -v l="$LOAD1" -v c="$CORES" 'BEGIN {
    p = int((l / c) * 100);
    if (p < 0) p = 0;
    if (p > 100) p = 100;
    print p;
}')

WIDTH=14
FILLED=$(( (PCT * WIDTH) / 100 ))
EMPTY=$(( WIDTH - FILLED ))
BAR="[ "
for ((i=0; i<FILLED; i++)); do BAR+="█"; done
for ((i=0; i<EMPTY; i++)); do BAR+="░"; done
BAR+=" ]"

echo "$BAR ($PCT%)"
