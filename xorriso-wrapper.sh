#!/bin/bash
# Xeno OS — xorriso wrapper enforcing ISO Level 3 for large SquashFS images
set -euo pipefail

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 <xorriso-args...>" >&2
    exit 1
fi

XORRISO_BIN="$(command -v xorriso || true)"
if [ -z "$XORRISO_BIN" ]; then
    echo "ERROR: xorriso not installed. Install with: sudo apt-get install -y xorriso" >&2
    exit 1
fi

ARGS=()
HAS_ISO_LEVEL=0
for arg in "$@"; do
    if [ "$arg" = "-iso-level" ]; then
        HAS_ISO_LEVEL=1
    fi
    ARGS+=("$arg")
done

if [ "$HAS_ISO_LEVEL" -eq 0 ]; then
    # Insert -iso-level 3 before the first non-option or append safely after -as mkisofs if present
    NEW_ARGS=()
    INSERTED=0
    for arg in "${ARGS[@]}"; do
        NEW_ARGS+=("$arg")
        if [ "$arg" = "mkisofs" ] && [ "$INSERTED" -eq 0 ]; then
            NEW_ARGS+=("-iso-level" "3")
            INSERTED=1
        fi
    done
    if [ "$INSERTED" -eq 0 ]; then
        NEW_ARGS=("-iso-level" "3" "${ARGS[@]}")
    fi
    exec "$XORRISO_BIN" "${NEW_ARGS[@]}"
else
    exec "$XORRISO_BIN" "${ARGS[@]}"
fi
