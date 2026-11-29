#!/bin/bash
# Xeno OS Master User Diagnostic & Troubleshooting Center

C_RESET="\033[0m"
C_BOLD="\033[1m"
C_CYAN="\033[38;2;136;192;208m"
C_GREEN="\033[38;2;163;190;140m"
C_YELLOW="\033[38;2;235;203;139m"
C_RED="\033[38;2;191;97;106m"
C_DIM="\033[2m"

[ -t 1 ] && clear 2>/dev/null || true
echo -e "${C_BOLD}${C_CYAN}"
cat << "BANNER"
 ░█──░█ ░█▀▀▀ ░█▄─░█ ░█▀▀█ ── ░█▀▀▄ ░█▀▀█ ░█▀▀▀ ▀▀█▀▀ ░█▀▀█ ░█▀▀█ 
 ─░█░█─ ░█▀▀▀ ░█░█░█ ░█──█ ── ░█─░█ ░█──█ ░█─── ─░█── ░█──█ ░█▄▄▀ 
 ░█──░█ ░█▄▄▄ ░█──▀█ ░█▄▄█ ── ░█▄▄▀ ░█▄▄█ ░█▄▄▄ ─░█── ░█▄▄█ ░█─░█ 
BANNER
echo -e "${C_RESET} ═══ XENO OS SYSTEM HEALTH & TROUBLESHOOTING CENTER ═══\n"

ISSUES=0

# 1. Storage & Memory
echo -e "${C_BOLD}▶ Checking Storage & Memory Compression (ZRAM)...${C_RESET}"
DISK_FREE=$(df -h / 2>/dev/null | awk 'NR==2 {print $4}' || echo "N/A")
RAM_FREE=$(free -h 2>/dev/null | awk '/Mem:/ {print $7}' || echo "N/A")
echo -e "  ${C_GREEN}✔${C_RESET} Root disk space available: ${C_BOLD}${DISK_FREE}${C_RESET}"
echo -e "  ${C_GREEN}✔${C_RESET} Available RAM: ${C_BOLD}${RAM_FREE}${C_RESET}"
if [ -e /dev/zram0 ]; then
    ZRAM_STATUS=$(zramctl /dev/zram0 2>/dev/null | awk 'NR==2 {print $3 " (compressed: " $4 ")"}' || echo "Active")
    echo -e "  ${C_GREEN}✔${C_RESET} ZRAM Compression active: ${C_BOLD}${ZRAM_STATUS}${C_RESET}"
else
    echo -e "  ${C_YELLOW}⚠${C_RESET} ZRAM block device not active"
fi

# 2. Display & Wayland Compositor
echo -e "\n${C_BOLD}▶ Checking Display Server & Graphics Acceleration...${C_RESET}"
if pgrep -x Hyprland >/dev/null 2>&1; then
    echo -e "  ${C_GREEN}✔${C_RESET} Hyprland compositor is running (PID: $(pgrep -x Hyprland))"
else
    echo -e "  ${C_YELLOW}⚠${C_RESET} Hyprland is not running in the current session"
fi

if [ -n "${WAYLAND_DISPLAY:-}" ]; then
    echo -e "  ${C_GREEN}✔${C_RESET} Wayland Display active: ${C_BOLD}${WAYLAND_DISPLAY}${C_RESET}"
else
    echo -e "  ${C_DIM}ℹ Wayland Display variable unset in this terminal context${C_RESET}"
fi

if [ -d /dev/dri ] && [ -n "$(ls /dev/dri 2>/dev/null)" ]; then
    echo -e "  ${C_GREEN}✔${C_RESET} DRM GPU Render nodes detected: $(ls /dev/dri 2>/dev/null | tr '\n' ' ')"
else
    echo -e "  ${C_YELLOW}⚠${C_RESET} No hardware DRM nodes found; Mesa software rasterizer (llvmpipe) active"
fi

# 3. Desktop Shell & IPC
echo -e "\n${C_BOLD}▶ Checking Astal Desktop Shell & Sockets...${C_RESET}"
if pgrep -f "bun run app.ts" >/dev/null 2>&1 || pgrep -f "xeno-desktop-shell" >/dev/null 2>&1; then
    echo -e "  ${C_GREEN}✔${C_RESET} Desktop shell process active"
else
    echo -e "  ${C_YELLOW}⚠${C_RESET} Desktop shell process not detected (Press Super+Shift+R to restart)"
fi

SOCKET_PATH="${XDG_RUNTIME_DIR:-/tmp}/xeno-ipc.sock"
[ ! -S "$SOCKET_PATH" ] && SOCKET_PATH="/tmp/xeno-ipc.sock"
if [ -S "$SOCKET_PATH" ]; then
    echo -e "  ${C_GREEN}✔${C_RESET} Reactive IPC socket ready at: ${C_BOLD}${SOCKET_PATH}${C_RESET}"
else
    echo -e "  ${C_YELLOW}⚠${C_RESET} IPC socket not found at $SOCKET_PATH"
fi

# 4. Network & DNS
echo -e "\n${C_BOLD}▶ Checking Network Connectivity & DNS...${C_RESET}"
if ping -c 1 -W 2 1.1.1.1 >/dev/null 2>&1; then
    echo -e "  ${C_GREEN}✔${C_RESET} Internet IP reachability OK (1.1.1.1)"
    if ping -c 1 -W 2 github.com >/dev/null 2>&1; then
        echo -e "  ${C_GREEN}✔${C_RESET} DNS host resolution operational"
    else
        echo -e "  ${C_YELLOW}⚠${C_RESET} DNS host resolution failed"
        ((ISSUES++))
    fi
else
    echo -e "  ${C_YELLOW}⚠${C_RESET} No external internet connection detected (Offline Mode)"
fi

# 5. Package Manager Consistency
echo -e "\n${C_BOLD}▶ Checking Package Database Integrity...${C_RESET}"
BROKEN=$(dpkg -l 2>/dev/null | awk '$1 ~ /U|H|R|F/ {print $2}' || true)
if [ -z "$BROKEN" ]; then
    echo -e "  ${C_GREEN}✔${C_RESET} DPKG package database clean (0 broken packages)"
else
    echo -e "  ${C_RED}✖${C_RESET} Broken packages found: $BROKEN"
    ((ISSUES++))
fi

echo -e "\n═══════════════════════════════════════════════════════════════════════"
if [ "$ISSUES" -eq 0 ]; then
    echo -e "  ${C_GREEN}${C_BOLD}✔ ALL CRITICAL SUBSYSTEMS AUDITED${C_RESET}"
else
    echo -e "  ${C_YELLOW}⚠ Detected $ISSUES attention item(s). Available Self-Healing Actions:${C_RESET}"
    echo -e "    1. Restart Desktop Shell:  ${C_CYAN}pkill -f xeno-desktop-shell${C_RESET}"
    echo -e "    2. Restart Hyprland:       ${C_CYAN}/usr/bin/xeno-start-hyprland${C_RESET}"
    echo -e "    3. Repair Packages:        ${C_CYAN}sudo dpkg --configure -a && sudo apt-get -f install${C_RESET}"
fi
echo -e "═══════════════════════════════════════════════════════════════════════\n"
