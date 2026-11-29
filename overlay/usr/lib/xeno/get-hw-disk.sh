#!/bin/bash
# Xeno OS Physical Storage Controller Engine
set -u
if [ ! -f /proc/mounts ] && [ "$(id -u)" -eq 0 ]; then
    mount -t proc proc /proc 2>/dev/null || true
fi

LINE=$(df -P / 2>/dev/null | awk 'NR==2 {print $2, $3, $4, $5}')
TOTAL_KB=$(echo "$LINE" | awk '{print $1}')
USED_KB=$(echo "$LINE" | awk '{print $2}')
PCT_STR=$(echo "$LINE" | awk '{print $4}' | tr -d '%')

if [ -n "${TOTAL_KB:-}" ] && [ "$TOTAL_KB" -gt 0 ] 2>/dev/null; then
    TOTAL_G=$(awk -v k="$TOTAL_KB" 'BEGIN {printf "%.2f", k/1048576}')
    USED_G=$(awk -v k="$USED_KB" 'BEGIN {printf "%.2f", k/1048576}')
    PCT=${PCT_STR:-0}
    PCT=$(( PCT < 0 ? 0 : (PCT > 100 ? 100 : PCT) ))

    WIDTH=14
    FILLED=$(( (PCT * WIDTH) / 100 ))
    EMPTY=$(( WIDTH - FILLED ))
    BAR="[ "
    for ((i=0; i<FILLED; i++)); do BAR+="█"; done
    for ((i=0; i<EMPTY; i++)); do BAR+="░"; done
    BAR+=" ]"

    echo "$BAR ${USED_G} GiB / ${TOTAL_G} GiB (${PCT}%)"
else
    echo "Unavailable (df / unreadable)"
fi
