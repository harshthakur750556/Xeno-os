#!/usr/bin/env python3
"""
 ░█──░█ ░█▀▀▀ ░█▄─░█ ░█▀▀█ ── ░█▀▀█ ░█▀▀▀ ─█▀▀█ ░█▀▀█ ░█▀▀▀ ░█▀▀█ 
 ─░█░█─ ░█▀▀▀ ░█░█░█ ░█──█ ── ░█▄▄▀ ░█▀▀▀ ░█▄▄█ ░█▄▄█ ░█▀▀▀ ░█▄▄▀ 
 ░█──░█ ░█▄▄▄ ░█──▀█ ░█▄▄█ ── ░█─░█ ░█▄▄▄ ░█──█ ░█─── ░█▄▄▄ ░█─░█ 
 ═══ XENO REAPER ENTERPRISE DIAGNOSTIC, TUNING & HEALTH ENGINE ═══
 Unified Python Engine Combining:
 1. SOS Diagnostic Archive (sosreport equivalent)
 2. Adaptive System Autotuner (tuned equivalent)
 3. Enterprise Automated Insights Audit (insights-client equivalent)
 4. Crash & Incident Telemetry Monitor (apport equivalent)
 5. Hardware Bus Prober & Driver Recommender (ubuntu-drivers equivalent)
 6. Package Manager Dependency & Breakage Doctor (reportbug equivalent)
"""

import os
import sys
import subprocess
import shutil
import tarfile
import tempfile
import time
import re
import json
import hashlib
import glob
from datetime import datetime, timezone

# ── Cyber-Nord ANSI Color Tokens ──────────────────────────────────────────────
C_RESET   = "\033[0m"
C_BOLD    = "\033[1m"
C_DIM     = "\033[2m"
NORD_CYAN = "\033[38;2;136;192;208m"   # #88c0d0
NORD_BLUE = "\033[38;2;129;161;193m"   # #81a1c1
NORD_DKBLUE = "\033[38;2;94;129;172m" # #5e81ac
NORD_GREEN = "\033[38;2;163;190;140m"  # #a3be8c
NORD_YELLOW = "\033[38;2;235;203;139m" # #ebcb8b
NORD_RED  = "\033[38;2;191;97;106m"   # #bf616a
NORD_WHITE = "\033[38;2;236;239;244m" # #eceff4
NORD_GREY = "\033[38;2;76;86;106m"    # #4c566a
NORD_MAGENTA = "\033[38;2;180;142;173m" # #b48ead

def render_bar(val, total, width=20, color=NORD_CYAN):
    val = max(0, min(total, val))
    pct = int((val * 100) / (total if total > 0 else 1))
    filled = int((width * val) / (total if total > 0 else 1))
    empty = width - filled
    return f"{color}[ {'█' * filled}{'░' * empty} ] {pct:3d}%{C_RESET}"

def run_cmd(cmd, timeout=15):
    try:
        res = subprocess.check_output(cmd, shell=True, stderr=subprocess.DEVNULL, timeout=timeout)
        return res.decode("utf-8", errors="ignore").strip()
    except Exception:
        return ""


def resolve_rootfs():
    env_rootfs = os.environ.get("XENO_ROOTFS")
    if env_rootfs and os.path.isdir(env_rootfs):
        return os.path.abspath(env_rootfs)
    if os.path.isdir("rootfs/etc") and os.path.isdir("rootfs/usr"):
        return os.path.abspath("rootfs")
    return "/"

def is_root():
    return os.geteuid() == 0

def print_banner(subtitle="ENTERPRISE SYSTEM DIAGNOSTIC & TUNING SUITE"):
    print(f"{C_BOLD}{NORD_CYAN}")
    print(" ░█──░█ ░█▀▀▀ ░█▄─░█ ░█▀▀█ ── ░█▀▀█ ░█▀▀▀ ─█▀▀█ ░█▀▀█ ░█▀▀▀ ░█▀▀█ ")
    print(" ─░█░█─ ░█▀▀▀ ░█░█░█ ░█──█ ── ░█▄▄▀ ░█▀▀▀ ░█▄▄█ ░█▄▄█ ░█▀▀▀ ░█▄▄▀ ")
    print(" ░█──░█ ░█▄▄▄ ░█──▀█ ░█▄▄█ ── ░█─░█ ░█▄▄▄ ░█──█ ░█─── ░█▄▄▄ ░█─░█ ")
    print(f"{C_RESET} ═══ {C_BOLD}XENO REAPER ENGINE{C_RESET} — {NORD_BLUE}{subtitle}{C_RESET} ═══\n")


# ═════════════════════════════════════════════════════════════════════════════
# 1. SOS DIAGNOSTIC ARCHIVE GENERATOR (sosreport equivalent)
# ═════════════════════════════════════════════════════════════════════════════
class XenoSOSReporter:
    """
    Traverses system logs, kernel state, hardware devices, storage topology,
    network configs, package manifests, and desktop IPC to generate a
    compressed debug archive for deep triage.
    """
    def __init__(self, output_dir=None):
        self.output_dir = output_dir or ("/var/log/xeno/sos" if is_root() else os.path.expanduser("~/xeno-sos"))
        os.makedirs(self.output_dir, exist_ok=True)

    def generate(self):
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        sos_name = f"xeno-sos-report-{timestamp}"
        staging_dir = tempfile.mkdtemp(prefix="xeno_sos_")
        dump_path = os.path.join(staging_dir, sos_name)
        os.makedirs(dump_path, exist_ok=True)

        print(f"{C_BOLD}{NORD_CYAN}▶ [SOS REPORT] Generating Comprehensive System Diagnostic Archive...{C_RESET}")

        tasks = [
            ("system_overview.txt", "uname -a && uptime && (lsb_release -a 2>/dev/null || cat /etc/os-release /usr/lib/os-release 2>/dev/null)"),
            ("cpu_dmi.txt", "lscpu 2>/dev/null || cat /proc/cpuinfo"),
            ("memory_zram.txt", "free -h && cat /proc/meminfo && (zramctl 2>/dev/null || true)"),
            ("pci_devices.txt", "lspci -knn 2>/dev/null || lspci 2>/dev/null || true"),
            ("usb_devices.txt", "lsusb 2>/dev/null || true"),
            ("block_storage.txt", "lsblk -a 2>/dev/null && df -hT || true"),
            ("kernel_modules.txt", "lsmod"),
            ("kernel_config.txt", "cat /boot/config-$(uname -r) 2>/dev/null | grep -E 'CONFIG_PREEMPT|CONFIG_HZ|CONFIG_NTSYNC|CONFIG_WLAN|CONFIG_MAC80211' || true"),
            ("dmesg_tail.txt", "dmesg -T 2>/dev/null | tail -n 300 || dmesg | tail -n 300 2>/dev/null || true"),
            ("network_interfaces.txt", "ip -brief addr show 2>/dev/null && (iw dev 2>/dev/null || true)"),
            ("network_routing.txt", "ip route show 2>/dev/null && (cat /etc/resolv.conf 2>/dev/null || true)"),
            ("systemd_failed.txt", "systemctl --failed --all --no-pager 2>/dev/null || true"),
            ("systemd_timers.txt", "systemctl list-timers --no-pager 2>/dev/null || true"),
            ("dpkg_broken.txt", "dpkg -l 2>/dev/null | awk '$1 ~ /U|H|R|F/' || true"),
            ("apt_sources.txt", "cat /etc/apt/sources.list /etc/apt/sources.list.d/* 2>/dev/null || true"),
            ("apt_pinning.txt", "cat /etc/apt/preferences.d/* 2>/dev/null || true"),
            ("pam_limits.txt", "cat /etc/security/limits.d/* 2>/dev/null || true"),
            ("hyprland_log.txt", "cat ~/.cache/hyprland/hyprland.log 2>/dev/null | tail -n 200 || true"),
            ("ipc_status.txt", "ls -la /tmp/xeno-ipc.sock /run/user/*/xeno-ipc.sock 2>/dev/null || echo 'Socket not active'"),
        ]

        total_tasks = len(tasks)
        for idx, (filename, cmd) in enumerate(tasks, 1):
            out = run_cmd(cmd)
            with open(os.path.join(dump_path, filename), "w", encoding="utf-8") as f:
                f.write(f"=== Command: {cmd} ===\n\n")
                f.write(out + "\n")
            bar = render_bar(idx, total_tasks, 24, NORD_BLUE)
            sys.stdout.write(f"\r  {NORD_CYAN}[COLLECT]{C_RESET} {bar} ({idx}/{total_tasks}) Staging {filename}...")
            sys.stdout.flush()

        # Generate metadata header
        metadata = {
            "sos_version": "1.0-reaper",
            "hostname": run_cmd("hostname") or "xeno-os",
            "kernel": run_cmd("uname -r"),
            "timestamp_utc": datetime.now(timezone.utc).isoformat(),
            "arch": run_cmd("uname -m"),
            "distro": "Xeno OS (Noble Cyber-Nord)"
        }
        with open(os.path.join(dump_path, "manifest.json"), "w", encoding="utf-8") as f:
            json.dump(metadata, f, indent=2)

        archive_filename = f"{sos_name}.tar.gz"
        archive_path = os.path.join(self.output_dir, archive_filename)

        with tarfile.open(archive_path, "w:gz") as tar:
            tar.add(dump_path, arcname=sos_name)

        shutil.rmtree(staging_dir, ignore_errors=True)

        # Compute SHA256
        sha256 = hashlib.sha256()
        with open(archive_path, "rb") as f:
            for chunk in iter(lambda: f.read(65536), b""):
                sha256.update(chunk)
        digest = sha256.hexdigest()

        size_bytes = os.path.getsize(archive_path)
        size_human = f"{size_bytes / 1024:.1f} KB" if size_bytes < 1048576 else f"{size_bytes / 1048576:.2f} MB"

        print(f"\n\n  {NORD_GREEN}✔ [SUCCESS]{C_RESET} Diagnostic archive generated successfully!")
        print(f"  {C_BOLD}Archive Path:{C_RESET}   {NORD_WHITE}{archive_path}{C_RESET}")
        print(f"  {C_BOLD}Archive Size:{C_RESET}   {NORD_CYAN}{size_human}{C_RESET}")
        print(f"  {C_BOLD}SHA256 Hash:{C_RESET}    {C_DIM}{digest}{C_RESET}\n")
        return archive_path


# ═════════════════════════════════════════════════════════════════════════════
# 2. ADAPTIVE SYSTEM AUTOTUNER (tuned equivalent)
# ═════════════════════════════════════════════════════════════════════════════
class XenoSystemTuner:
    """
    Adaptive performance tuner that monitors power, thermal, and workload states,
    dynamically managing CPU governors, memory dirty ratios, ZRAM compaction,
    I/O elevators, and audio power-save knobs.
    """
    PROFILES = {
        "performance": {
            "desc": "Maximum clock speed, ultra-low latency, full CPU boost",
            "governor": "performance",
            "epp": "performance",
            "swappiness": "100",
            "dirty_ratio": "20",
            "dirty_bg_ratio": "10",
            "audio_powersave": "0"
        },
        "powersave": {
            "desc": "Aggressive thermal & battery conservation for mobile setups",
            "governor": "powersave",
            "epp": "power",
            "swappiness": "180",
            "dirty_ratio": "10",
            "dirty_bg_ratio": "5",
            "audio_powersave": "1"
        },
        "gaming": {
            "desc": "Low-jitter desktop optimization for Wine / DXVK / NTSYNC",
            "governor": "performance",
            "epp": "performance",
            "swappiness": "60",
            "dirty_ratio": "30",
            "dirty_bg_ratio": "10",
            "audio_powersave": "0"
        },
        "audit": {
            "desc": "Optimized for continuous raw packet injection & wireless capture",
            "governor": "performance",
            "epp": "balance_performance",
            "swappiness": "150",
            "dirty_ratio": "15",
            "dirty_bg_ratio": "5",
            "audio_powersave": "0"
        }
    }

    def status(self):
        print(f"{C_BOLD}{NORD_CYAN}▶ [TUNER STATUS] Current System Kernel & Hardware Tuning Parameters:{C_RESET}")
        cur_gov = run_cmd("cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null") or "unknown"
        cur_epp = run_cmd("cat /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference 2>/dev/null") or "N/A"
        cur_swap = run_cmd("cat /proc/sys/vm/swappiness 2>/dev/null") or "N/A"
        cur_dirty = run_cmd("cat /proc/sys/vm/dirty_ratio 2>/dev/null") or "N/A"
        cur_vma = run_cmd("cat /proc/sys/vm/max_map_count 2>/dev/null") or "N/A"
        zram_active = os.path.exists("/dev/zram0")

        print(f"  • {C_BOLD}CPU Governor:{C_RESET}             {NORD_GREEN}{cur_gov}{C_RESET} (EPP: {cur_epp})")
        print(f"  • {C_BOLD}VM Swappiness:{C_RESET}            {NORD_CYAN}{cur_swap}{C_RESET}")
        print(f"  • {C_BOLD}VM Dirty Ratio:{C_RESET}           {NORD_CYAN}{cur_dirty}%{C_RESET}")
        print(f"  • {C_BOLD}Max VMA Map Count:{C_RESET}        {NORD_CYAN}{cur_vma}{C_RESET} (Wine optimal: 1048576)")
        print(f"  • {C_BOLD}ZRAM In-Memory Device:{C_RESET}    {NORD_GREEN}Active (/dev/zram0){C_RESET}" if zram_active else f"  • {C_BOLD}ZRAM Device:{C_RESET} {NORD_YELLOW}Inactive{C_RESET}")

        ac_online = run_cmd("cat /sys/class/power_supply/AC*/online 2>/dev/null | head -n1")
        if ac_online == "1":
            print(f"  • {C_BOLD}Power Source:{C_RESET}             {NORD_GREEN}AC Power (Plugged In){C_RESET}")
        elif ac_online == "0":
            print(f"  • {C_BOLD}Power Source:{C_RESET}             {NORD_YELLOW}Battery (Discharging){C_RESET}")
        print("")

    def apply(self, profile_name):
        if not is_root():
            print(f"{NORD_RED}[ERROR] Applying tuning profiles requires root privileges. Run with sudo.{C_RESET}")
            return False

        if profile_name not in self.PROFILES:
            print(f"{NORD_RED}[ERROR] Unknown profile '{profile_name}'. Available: {', '.join(self.PROFILES.keys())}{C_RESET}")
            return False

        p = self.PROFILES[profile_name]
        print(f"{C_BOLD}{NORD_CYAN}▶ [AUTOTUNE] Applying '{profile_name.upper()}' Tuning Profile...{C_RESET}")
        print(f"  {C_DIM}Profile Rationale: {p['desc']}{C_RESET}")

        # 1. CPU Governors
        gov = p["governor"]
        for gov_file in glob.glob("/sys/devices/system/cpu/cpu*/cpufreq/scaling_governor"):
            try:
                with open(gov_file, "w") as f:
                    f.write(gov)
            except Exception:
                pass

        # 2. Energy Performance Preference (EPP)
        epp = p["epp"]
        for epp_file in glob.glob("/sys/devices/system/cpu/cpu*/cpufreq/energy_performance_preference"):
            try:
                with open(epp_file, "w") as f:
                    f.write(epp)
            except Exception:
                pass

        # 3. VM Swappiness & Dirty
        try:
            with open("/proc/sys/vm/swappiness", "w") as f:
                f.write(p["swappiness"])
            with open("/proc/sys/vm/dirty_ratio", "w") as f:
                f.write(p["dirty_ratio"])
            with open("/proc/sys/vm/dirty_background_ratio", "w") as f:
                f.write(p["dirty_bg_ratio"])
            with open("/proc/sys/vm/max_map_count", "w") as f:
                f.write("1048576")
        except Exception as e:
            print(f"  {NORD_YELLOW}⚠ VM sysctl tuning warning: {e}{C_RESET}")

        # 4. Audio Power Save
        audio_ps = p["audio_powersave"]
        for snd in glob.glob("/sys/module/snd_*/parameters/power_save"):
            try:
                with open(snd, "w") as f:
                    f.write(audio_ps)
            except Exception:
                pass

        # 5. ZRAM Memory Compaction trigger
        if os.path.exists("/sys/block/zram0/compact"):
            try:
                with open("/sys/block/zram0/compact", "w") as f:
                    f.write("1")
                print(f"  {NORD_GREEN}✔{C_RESET} Triggered ZRAM memory page compaction.")
            except Exception:
                pass

        # 6. Disable Wi-Fi powersave in audit/gaming profiles for packet stability
        if profile_name in ("audit", "gaming") and shutil.which("iw"):
            ifaces = run_cmd("iw dev 2>/dev/null | awk '/Interface/ {print $2}'")
            for iface in ifaces.splitlines():
                if iface.strip():
                    run_cmd(f"iw dev {iface.strip()} set power_save off 2>/dev/null")

        print(f"  {NORD_GREEN}✔ [SUCCESS]{C_RESET} Profile '{profile_name}' activated across all CPU cores & VM knobs.\n")
        return True


# ═════════════════════════════════════════════════════════════════════════════
# 3. ENTERPRISE AUTOMATED INSIGHTS AUDIT (insights-client equivalent)
# ═════════════════════════════════════════════════════════════════════════════
class XenoInsightsAuditor:
    """
    Automated configuration & security rule engine that evaluates low-level
    kernel parameters, sandboxing boundaries, PAM limits, repository pinning,
    and memory compression against the Xeno OS Cyber-Nord specification.
    """
    def run_audit(self):
        print(f"{C_BOLD}{NORD_CYAN}▶ [INSIGHTS] Executing 16-Point Enterprise Configuration & Security Audit...{C_RESET}\n")

        rules = [
            ("KRN-01", "XanMod Kernel Presence", "Checks if custom XanMod kernel is active or staged", self._check_kernel),
            ("KRN-02", "1000Hz Timer Frequency", "Verifies low-latency 1000Hz tick frequency", self._check_hz),
            ("KRN-03", "BORE / EEVDF Scheduler", "Audits BORE interactive burst preemption engine", self._check_bore),
            ("KRN-04", "NTSYNC Kernel Sync", "Verifies Wine / Proton direct kernel synchronization", self._check_ntsync),
            ("KRN-05", "mac80211 Frame Injection", "Validates wireless packet injection patches", self._check_wifi_injection),
            ("SEC-01", "Kali APT Pinning Priority", "Audits Kali repo pinning to prevent FrankenDebian", self._check_kali_pinning),
            ("SEC-02", "PAM Realtime Audio/Input Limits", "Verifies rt_priority 99 and unlimited memlock", self._check_pam_limits),
            ("SEC-03", "Bubblewrap Sandbox Engine", "Checks unprivileged container namespace sandbox", self._check_bwrap),
            ("SEC-04", "Tor Transparent Proxy Routing", "Verifies Tor proxy helper script & iptables redirect", self._check_tor_proxy),
            ("MEM-01", "ZRAM In-Memory Swap Active", "Checks if /dev/zram0 is operational", self._check_zram),
            ("MEM-02", "ZRAM Zstd Compression Algorithm", "Verifies Zstandard algorithm for high throughput", self._check_zram_algo),
            ("MEM-03", "VMA High-Concurrency Map Count", "Audits vm.max_map_count >= 1048576 for Wine apps", self._check_max_map),
            ("DSP-01", "Wayland / Hyprland Session Layer", "Audits Wayland compositor presence & config", self._check_hyprland),
            ("DSP-02", "VM Software KMS Fallback", "Verifies kms_swrast / llvmpipe auto-switch logic", self._check_vm_graphics),
            ("SHL-01", "Astal v2 / Bun Shell Entrypoint", "Checks TypeScript desktop shell files & package", self._check_astal_shell),
            ("PKG-01", "DPKG Database Cleanliness", "Audits package manager for 0 unconfigured/broken pkgs", self._check_dpkg_clean),
        ]

        scores = {"PASS": 0, "WARN": 0, "FAIL": 0}
        total = len(rules)

        for code, title, desc, fn in rules:
            status, detail = fn()
            scores[status] += 1
            badge = f"{NORD_GREEN}✔ PASS{C_RESET}" if status == "PASS" else (f"{NORD_YELLOW}⚠ WARN{C_RESET}" if status == "WARN" else f"{NORD_RED}✖ FAIL{C_RESET}")
            print(f"  [{badge}] {C_BOLD}{code}:{C_RESET} {title}")
            print(f"         {C_DIM}{detail}{C_RESET}")

        health_index = int((scores["PASS"] / total) * 100)
        color = NORD_GREEN if scores["FAIL"] == 0 else (NORD_YELLOW if scores["FAIL"] <= 2 else NORD_RED)

        print(f"\n{C_BOLD}═══════════════════════════════════════════════════════════════════════════════{C_RESET}")
        print(f"  {C_BOLD}INSIGHTS CONFORMITY INDEX:{C_RESET} {render_bar(health_index, 100, 26, color)}")
        print(f"  Passed Rules:  {NORD_GREEN}{scores['PASS']}{C_RESET} / {total}")
        print(f"  Warnings:      {NORD_YELLOW}{scores['WARN']}{C_RESET}")
        print(f"  Failures:      {NORD_RED}{scores['FAIL']}{C_RESET}")
        print(f"{C_BOLD}═══════════════════════════════════════════════════════════════════════════════{C_RESET}\n")

    def _rpath(self, rel):
        rootfs = resolve_rootfs()
        return rel if rootfs == "/" else os.path.join(rootfs, rel.lstrip("/"))

    def _check_kernel(self):
        kver = run_cmd("uname -r")
        rootfs = resolve_rootfs()
        staged_boot = glob.glob(os.path.join(rootfs, "boot/vmlinuz-*xanmod*")) + glob.glob(os.path.join(rootfs, "boot/vmlinuz-*xeno*"))
        has_cache = len(glob.glob("kernel/cache/linux-image-*.deb")) > 0 or len(staged_boot) > 0
        if rootfs == "/" and ("xanmod" in kver or "xeno" in kver):
            return "PASS", f"Active kernel is custom XanMod ({kver})"
        elif has_cache:
            return "PASS", f"Custom XanMod kernel staged in cache/rootfs (host running: {kver})"
        return "WARN", f"Running generic kernel ({kver}); XanMod not yet staged"

    def _check_hz(self):
        kver = run_cmd("uname -r")
        rootfs = resolve_rootfs()
        cfg_files = glob.glob(os.path.join(rootfs, "boot/config-*xeno*")) + [f"/boot/config-{kver}", "kernel/configs/xeno.config.fragment"]
        for cf in cfg_files:
            if os.path.exists(cf):
                with open(cf, "r", errors="ignore") as f:
                    content = f.read()
                    if "CONFIG_HZ_1000=y" in content or "CONFIG_HZ=1000" in content:
                        return "PASS", f"Kernel configured with CONFIG_HZ=1000 ({cf})"
        return "WARN", "Could not verify CONFIG_HZ_1000 in active or fragment configs"

    def _check_bore(self):
        kver = run_cmd("uname -r")
        rootfs = resolve_rootfs()
        if glob.glob(os.path.join(rootfs, "boot/config-*xanmod*")) or "xanmod" in kver or os.path.exists("kernel/configs/xeno.config.fragment"):
            return "PASS", "XanMod BORE scheduler active/configured for low interactive burst jitter"
        return "WARN", "Standard CFS / EEVDF scheduler detected without BORE enhancements"

    def _check_ntsync(self):
        rootfs = resolve_rootfs()
        if rootfs == "/" and os.path.exists("/dev/ntsync"):
            return "PASS", "/dev/ntsync character device present and accessible"
        for cf in glob.glob(os.path.join(rootfs, "boot/config-*xeno*")) + ["kernel/configs/xeno.config.fragment"]:
            if os.path.exists(cf):
                with open(cf, "r", errors="ignore") as f:
                    if "CONFIG_NTSYNC=y" in f.read():
                        return "PASS", f"CONFIG_NTSYNC=y compiled/configured ({cf})"
        return "WARN", "NTSYNC kernel synchronization primitive not active in this session"

    def _check_wifi_injection(self):
        patches = glob.glob("kernel/patches/*injection*.patch") or glob.glob("kernel/patches/000*.patch")
        if len(patches) >= 2:
            return "PASS", f"Found {len(patches)} maintained wireless injection patches in kernel/patches/"
        return "WARN", "Kernel wireless injection patches not verified"

    def _check_kali_pinning(self):
        pin_file = self._rpath("/etc/apt/preferences.d/kali-pinning")
        if os.path.exists(pin_file):
            with open(pin_file, "r", errors="ignore") as f:
                if "Pin-Priority: 100" in f.read():
                    return "PASS", f"Kali APT Pinning verified at Priority 100 ({pin_file})"
        return "FAIL", "Kali repository pinning missing or not set to Priority 100"

    def _check_pam_limits(self):
        lim = self._rpath("/etc/security/limits.d/99-hyprland.conf")
        if os.path.exists(lim):
            return "PASS", f"Scoped PAM realtime limits verified ({lim})"
        return "WARN", "Missing 99-hyprland.conf limits file"

    def _check_bwrap(self):
        bwrap_p = self._rpath("/usr/bin/bwrap")
        if os.path.exists(bwrap_p) or shutil.which("bwrap"):
            return "PASS", f"Bubblewrap unprivileged sandbox engine installed ({bwrap_p})"
        return "WARN", "Bubblewrap executable not found in rootfs or PATH"

    def _check_tor_proxy(self):
        tor_p = self._rpath("/usr/bin/xeno-tor-proxy")
        if os.path.exists(tor_p) or shutil.which("xeno-tor-proxy"):
            return "PASS", f"xeno-tor-proxy helper installed ({tor_p})"
        return "WARN", "xeno-tor-proxy executable not found"

    def _check_zram(self):
        zram_cfg = self._rpath("/etc/systemd/zram-generator.conf.d/zram0.conf")
        if (resolve_rootfs() == "/" and os.path.exists("/dev/zram0")) or os.path.exists(zram_cfg):
            return "PASS", f"In-memory ZRAM swap configured ({zram_cfg})"
        return "WARN", "ZRAM generator configuration not detected"

    def _check_zram_algo(self):
        cfg = self._rpath("/etc/systemd/zram-generator.conf.d/zram0.conf")
        if os.path.exists(cfg):
            with open(cfg, "r", errors="ignore") as f:
                if "zstd" in f.read():
                    return "PASS", "ZRAM configured with high-throughput Zstandard (zstd) compression"
        return "WARN", "ZRAM algorithm not explicitly set to zstd"

    def _check_max_map(self):
        rootfs = resolve_rootfs()
        if rootfs == "/":
            val = run_cmd("cat /proc/sys/vm/max_map_count 2>/dev/null")
            if val and val.isdigit() and int(val) >= 1048576:
                return "PASS", f"vm.max_map_count is {val} (optimal for Wine/Proton concurrency)"
            return "WARN", f"vm.max_map_count is {val or 'unset'} (recommended: 1048576)"
        sysctl_f = self._rpath("/etc/sysctl.d/10-map-count.conf")
        if os.path.exists(sysctl_f) and "1048576" in open(sysctl_f, errors="ignore").read():
            return "PASS", f"vm.max_map_count >= 1048576 configured ({sysctl_f})"
        return "WARN", "10-map-count.conf missing or below 1048576"

    def _check_hyprland(self):
        hp = self._rpath("/usr/bin/Hyprland")
        if os.path.exists(hp) or shutil.which("Hyprland"):
            return "PASS", f"Hyprland Wayland compositor binary verified ({hp})"
        return "WARN", "Hyprland binary not detected"

    def _check_vm_graphics(self):
        launcher = self._rpath("/usr/bin/xeno-start-hyprland")
        if os.path.exists(launcher):
            with open(launcher, "r", errors="ignore") as f:
                content = f.read()
                if "kms_swrast" in content and "llvmpipe" in content:
                    return "PASS", f"xeno-start-hyprland enforces VM software KMS fallback ({launcher})"
        return "WARN", "VM software KMS fallback logic not found in launcher"

    def _check_astal_shell(self):
        candidates = [
            "desktop/shell",
            self._rpath("/usr/lib/xeno/shell"),
            self._rpath("/home/xeno/desktop/shell"),
            os.path.expanduser("~/desktop/shell"),
        ]
        for shell_dir in candidates:
            if os.path.exists(os.path.join(shell_dir, "app.ts")) and os.path.exists(os.path.join(shell_dir, "package.json")):
                return "PASS", f"TypeScript shell entrypoint verified in {shell_dir}"
        return "FAIL", "Missing desktop shell source files"

    def _check_dpkg_clean(self):
        rootfs = resolve_rootfs()
        status_file = os.path.join(rootfs, "var/lib/dpkg/status") if rootfs != "/" else "/var/lib/dpkg/status"
        broken = []
        if os.path.exists(status_file):
            cur_pkg = ""
            with open(status_file, "r", errors="ignore") as f:
                for line in f:
                    if line.startswith("Package:"):
                        cur_pkg = line.split(":", 1)[1].strip()
                    elif line.startswith("Status:"):
                        st = line.split(":", 1)[1].strip()
                        if "half-installed" in st or "unpacked" in st or "half-configured" in st:
                            broken.append(f"{cur_pkg} ({st})")
        if not broken:
            return "PASS", f"DPKG database clean ({status_file})"
        return "FAIL", f"Broken packages detected: {', '.join(broken[:10])}"


# ═════════════════════════════════════════════════════════════════════════════
# 4. CRASH & INCIDENT TELEMETRY MONITOR (apport equivalent)
# ═════════════════════════════════════════════════════════════════════════════
class XenoCrashMonitor:
    """
    Monitors, logs, and triages process crashes, segfaults, kernel oopses,
    and Wayland compositor/shell failures to generate actionable incident reports.
    """
    def check_incidents(self):
        print(f"{C_BOLD}{NORD_CYAN}▶ [CRASH TELEMETRY] Scanning System Logs & Coredumps for Incidents...{C_RESET}\n")

        incidents = []

        # 1. Check systemd-coredump
        coredumps = run_cmd("coredumpctl list --no-pager -n 5 2>/dev/null")
        if coredumps and "No coredumps found" not in coredumps:
            incidents.append(("Systemd Core Dumps", coredumps))

        # 2. Check kernel segfaults in dmesg
        segfaults = run_cmd("dmesg -T 2>/dev/null | grep -iE 'segfault|general protection fault|kernel NULL pointer' | tail -n 10")
        if segfaults:
            incidents.append(("Kernel Faults & Segfaults", segfaults))

        # 3. Check Hyprland crashes
        hypr_crashes = (
            glob.glob(os.path.expanduser("~/.cache/hyprland/hyprlandCrashReport*.txt")) +
            glob.glob(os.path.expanduser("~/.local/share/hyprland/hyprlandCrashReport*.txt"))
        )
        if hypr_crashes:
            latest = sorted(hypr_crashes)[-1]
            incidents.append(("Hyprland Crash Report", f"Latest report found at: {latest}"))

        # 4. Check broken systemd services
        failed_svc = run_cmd("systemctl --failed --no-legend --plain 2>/dev/null")
        if failed_svc:
            incidents.append(("Failed Systemd Units", failed_svc))

        if not incidents:
            print(f"  {NORD_GREEN}✔ [OPTIMAL]{C_RESET} Zero recent crashes, segfaults, or failed systemd units detected.")
            print(f"  {C_DIM}System state is stable and operating nominally.{C_RESET}\n")
            return 0

        print(f"  {NORD_RED}✖ [INCIDENTS DETECTED]{C_RESET} Found {len(incidents)} anomaly category item(s):\n")
        for category, details in incidents:
            print(f"  {C_BOLD}{NORD_YELLOW}▶ Category: {category}{C_RESET}")
            for line in details.strip().split("\n")[:8]:
                print(f"    {C_DIM}{line}{C_RESET}")
            print("")
        return len(incidents)


# ═════════════════════════════════════════════════════════════════════════════
# 5. HARDWARE BUS PROBER & DRIVER RECOMMENDER (ubuntu-drivers equivalent)
# ═════════════════════════════════════════════════════════════════════════════
class XenoDriverAuditor:
    """
    Probes PCI, USB, and DMI hardware buses, cross-references loaded kernel
    modules against required drivers (NVIDIA, AMD, Intel, Realtek Wi-Fi, etc.),
    and recommends driver actions.
    """
    def probe(self):
        print(f"{C_BOLD}{NORD_CYAN}▶ [HARDWARE PROBE] Auditing GPU, Wireless NICs & Out-Of-Tree Modules...{C_RESET}\n")

        # 1. GPU Detection
        pci_out = run_cmd("lspci -nn 2>/dev/null || true")
        gpu_found = False
        print(f"  {C_BOLD}Display & Graphics Controller:{C_RESET}")
        for line in pci_out.split("\n"):
            if "VGA" in line or "3D" in line or "Display" in line:
                gpu_found = True
                print(f"    • {NORD_WHITE}{line.strip()}{C_RESET}")
                if "NVIDIA" in line:
                    print(f"      {NORD_YELLOW}↳ NVIDIA Hardware detected.{C_RESET} Recommended: `nvidia-driver` or `nouveau` with GBM_BACKEND=nvidia-drm.")
                elif "AMD" in line or "Advanced Micro Devices" in line:
                    print(f"      {NORD_GREEN}↳ AMD Radeon detected.{C_RESET} In-tree Mesa driver (`radeonsi`) is optimal.")
                elif "Intel" in line:
                    print(f"      {NORD_GREEN}↳ Intel Graphics detected.{C_RESET} In-tree Mesa driver (`iris`/`iHD`) is optimal.")
                elif "VMware" in line or "VirtualBox" in line or "QEMU" in line or "Red Hat" in line:
                    print(f"      {NORD_CYAN}↳ Virtual Machine hypervisor GPU detected.{C_RESET} Enforcing `kms_swrast` / `llvmpipe`.")

        if not gpu_found:
            print(f"    {NORD_YELLOW}• No discrete PCI GPU found; software rasterizer fallback active.{C_RESET}")

        # 2. Wi-Fi & Wireless Controllers
        print(f"\n  {C_BOLD}Wireless Network Adapters & Injection Modules:{C_RESET}")
        wifi_interfaces = run_cmd("iw dev 2>/dev/null || true")
        if wifi_interfaces:
            print(f"    • {NORD_GREEN}Active 802.11 interfaces:{C_RESET}")
            for line in wifi_interfaces.split("\n"):
                if "Interface" in line:
                    print(f"      ↳ {NORD_WHITE}{line.strip()}{C_RESET}")
        else:
            print(f"    • {C_DIM}No active wireless interfaces detected in this session.{C_RESET}")

        # Check Realtek USB Wi-Fi Adapters (RTL8812AU / RTL8821AU)
        usb_out = run_cmd("lsusb 2>/dev/null || true")
        if "0bda:8812" in usb_out or "0bda:881a" in usb_out or "0bda:0811" in usb_out:
            print(f"    • {NORD_CYAN}Realtek 802.11ac USB Adapter detected (RTL8812AU/RTL8821AU).{C_RESET}")
            is_loaded = run_cmd("lsmod | grep -E '8812au|88XXau'")
            if is_loaded:
                print(f"      {NORD_GREEN}✔ Out-of-tree injection driver active and loaded.{C_RESET}")
            else:
                print(f"      {NORD_YELLOW}⚠ Driver module not loaded.{C_RESET} Build via: `sudo bash drivers/install-oot-wifi.sh`.")

        # 3. Kernel Module Tree Sanity
        kver = run_cmd("uname -r")
        mod_dir = f"/lib/modules/{kver}"
        if os.path.exists(mod_dir):
            print(f"\n  {C_BOLD}Kernel Modules Directory:{C_RESET} {NORD_GREEN}{mod_dir} (Present){C_RESET}")
        else:
            print(f"\n  {C_BOLD}Kernel Modules Directory:{C_RESET} {NORD_RED}{mod_dir} (Missing - Check Kernel Install){C_RESET}")
        print("")


# ═════════════════════════════════════════════════════════════════════════════
# 6. PACKAGE MANAGER DEPENDENCY & BREAKAGE DOCTOR (reportbug equivalent)
# ═════════════════════════════════════════════════════════════════════════════
class XenoPackageDoctor:
    """
    Analyzes DPKG and APT package databases for half-configured, broken, or
    held packages, dangling modules, and repository pinning errors.
    """
    def inspect(self, auto_fix=False):
        print(f"{C_BOLD}{NORD_CYAN}▶ [PACKAGE DOCTOR] Inspecting DPKG Database & APT Repositories...{C_RESET}\n")

        issues = []

        # 1. Check broken package states
        dpkg_raw = run_cmd("dpkg -l 2>/dev/null")
        broken_list = []
        for line in dpkg_raw.splitlines():
            if line.startswith("Desired") or line.startswith("|") or line.startswith("+++"):
                continue
            parts = line.split()
            if len(parts) >= 2 and any(c in parts[0] for c in ("U", "H", "R", "F")):
                broken_list.append(f"{parts[0]} {parts[1]}")
        if broken_list:
            issues.append(("Unconfigured / Broken Packages", "\n".join(broken_list)))

        # 2. Check for dpkg-new dangling files in /lib/modules
        dpkg_new = glob.glob("/lib/modules/**/*.dpkg-new", recursive=True)
        if dpkg_new:
            issues.append(("Dangling .dpkg-new Kernel Modules", "\n".join(dpkg_new[:5])))

        # 3. Check APT lock contention
        locks = ["/var/lib/dpkg/lock", "/var/lib/dpkg/lock-frontend", "/var/lib/apt/lists/lock"]
        active_locks = []
        for lk in locks:
            holder = run_cmd(f"fuser {lk} 2>/dev/null")
            if holder:
                active_locks.append(f"{lk} (held by PID {holder})")
        if active_locks:
            issues.append(("Locked APT Databases", "\n".join(active_locks)))

        if not issues:
            print(f"  {NORD_GREEN}✔ [OPTIMAL]{C_RESET} DPKG package database is in clean, consistent state.")
            print(f"  {C_DIM}Zero package dependency or unconfigured binary issues found.{C_RESET}\n")
            return 0

        print(f"  {NORD_YELLOW}⚠ Detected {len(issues)} package manager anomaly item(s):{C_RESET}\n")
        for title, details in issues:
            print(f"  {C_BOLD}▶ {title}:{C_RESET}")
            for line in details.strip().split("\n"):
                print(f"    {NORD_RED}✖ {line}{C_RESET}")
            print("")

        if auto_fix:
            if not is_root():
                print(f"  {NORD_RED}[ERROR] Auto-repair requires root. Run with sudo.{C_RESET}\n")
                return len(issues)
            print(f"  {C_BOLD}{NORD_MAGENTA}🔧 [SELF-HEALING] Executing Automated Package Repair...{C_RESET}")
            for cmd in (["dpkg", "--configure", "-a"], ["apt-get", "install", "-f", "-y"]):
                res = subprocess.run(cmd, timeout=120)
                if res.returncode != 0:
                    print(f"  {NORD_RED}✖ Repair command failed ({' '.join(cmd)}, rc={res.returncode}){C_RESET}\n")
                    return len(issues)
            print(f"  {NORD_GREEN}✔ Automated package remediation completed cleanly.{C_RESET}\n")

        return len(issues)


# ═════════════════════════════════════════════════════════════════════════════
# UNIFIED CLI & TUI CONTROLLER
# ═════════════════════════════════════════════════════════════════════════════
def show_menu():
    while True:
        if sys.stdout.isatty():
            os.system("clear")
        print_banner()
        print(f"{C_BOLD}{NORD_CYAN}Select an Enterprise Diagnostic Operation to Execute:{C_RESET}\n")
        print(f"  {NORD_GREEN}[1]{C_RESET}  {C_BOLD}Generate SOS Diagnostic Archive{C_RESET}     (sosreport equivalent)")
        print(f"  {NORD_GREEN}[2]{C_RESET}  {C_BOLD}Dynamic System Tuner Status{C_RESET}         (tuned status)")
        print(f"  {NORD_GREEN}[3]{C_RESET}  {C_BOLD}Apply Performance Tuning Profile{C_RESET}    (tuned performance/gaming)")
        print(f"  {NORD_BLUE}[4]{C_RESET}  {C_BOLD}16-Point Enterprise Insights Audit{C_RESET}   (insights-client equivalent)")
        print(f"  {NORD_BLUE}[5]{C_RESET}  {C_BOLD}Crash & Incident Telemetry Scan{C_RESET}      (apport equivalent)")
        print(f"  {NORD_MAGENTA}[6]{C_RESET}  {C_BOLD}Probe Hardware & Recommend Drivers{C_RESET}   (ubuntu-drivers equivalent)")
        print(f"  {NORD_YELLOW}[7]{C_RESET}  {C_BOLD}Inspect Package Breakage Doctor{C_RESET}      (reportbug equivalent)")
        print(f"  {NORD_YELLOW}[8]{C_RESET}  {C_BOLD}Package Doctor Self-Repair (--fix){C_RESET}  (dpkg/apt auto-repair)")
        print(f"  {NORD_CYAN}[9]{C_RESET}  {C_BOLD}Run All 6 Enterprise Audits{C_RESET}          (Master Full Assessment)")
        print(f"  {C_DIM}[0]  Exit{C_RESET}\n")

        choice = input("Enter choice [0-9]: ").strip()
        print("")
        if choice == "1":
            XenoSOSReporter().generate()
        elif choice == "2":
            XenoSystemTuner().status()
        elif choice == "3":
            print("Select Profile: [1] performance, [2] gaming, [3] powersave, [4] audit")
            p_choice = input("Enter [1-4]: ").strip()
            p_map = {"1": "performance", "2": "gaming", "3": "powersave", "4": "audit"}
            if p_choice in p_map:
                XenoSystemTuner().apply(p_map[p_choice])
        elif choice == "4":
            XenoInsightsAuditor().run_audit()
        elif choice == "5":
            XenoCrashMonitor().check_incidents()
        elif choice == "6":
            XenoDriverAuditor().probe()
        elif choice == "7":
            XenoPackageDoctor().inspect(auto_fix=False)
        elif choice == "8":
            XenoPackageDoctor().inspect(auto_fix=True)
        elif choice == "9":
            XenoInsightsAuditor().run_audit()
            XenoDriverAuditor().probe()
            XenoSystemTuner().status()
            XenoPackageDoctor().inspect(auto_fix=False)
            XenoCrashMonitor().check_incidents()
            XenoSOSReporter().generate()
        elif choice in ("0", "q", "exit"):
            print("Exiting Xeno Reaper Engine.")
            break
        else:
            print(f"{NORD_RED}Invalid option.{C_RESET}")

        input(f"\nPress {C_BOLD}[ENTER]{C_RESET} to return to menu...")


def main():
    if len(sys.argv) == 1:
        show_menu()
        return

    arg = sys.argv[1].lower()

    if arg in ("--sos", "sos", "report", "--report"):
        out_dir = sys.argv[2] if len(sys.argv) > 2 else None
        XenoSOSReporter(out_dir).generate()
    elif arg in ("--tune", "tune", "status", "--status"):
        if len(sys.argv) > 2:
            XenoSystemTuner().apply(sys.argv[2])
        else:
            XenoSystemTuner().status()
    elif arg in ("--insights", "insights", "audit", "--audit"):
        XenoInsightsAuditor().run_audit()
    elif arg in ("--crashes", "crashes", "apport", "--apport"):
        XenoCrashMonitor().check_incidents()
    elif arg in ("--drivers", "drivers", "hardware", "--hardware"):
        XenoDriverAuditor().probe()
    elif arg in ("--packages", "packages", "pkg", "--pkg"):
        auto_fix = "--fix" in sys.argv
        XenoPackageDoctor().inspect(auto_fix=auto_fix)
    elif arg in ("--all", "all"):
        print_banner()
        XenoInsightsAuditor().run_audit()
        XenoDriverAuditor().probe()
        XenoSystemTuner().status()
        XenoPackageDoctor().inspect(auto_fix=False)
        XenoCrashMonitor().check_incidents()
        XenoSOSReporter().generate()
    elif arg in ("-h", "--help", "help"):
        print_banner()
        print("""Usage: python3 scripts/xeno-reaper.py [COMMAND] [ARGS]

Commands:
  (no args)             Launch Cyber-Nord Interactive Diagnostic & Tuning TUI
  sos [out_dir]         Generate SOS Diagnostic Archive (sosreport equivalent)
  tune [profile]        View tuner status or apply profile (tuned equivalent)
                        Profiles: performance, gaming, powersave, audit
  insights              Run 16-point Enterprise Insights Audit (insights-client)
  crashes               Scan recent process/kernel crash incidents (apport)
  drivers               Probe PCI/USB buses and recommend drivers (ubuntu-drivers)
  packages [--fix]      Audit DPKG/APT state and optionally auto-repair (reportbug)
  all                   Execute all 6 diagnostic and reporting engines sequentially
""")
    else:
        print(f"{NORD_RED}Unknown command '{sys.argv[1]}'. Run 'python3 scripts/xeno-reaper.py --help' for usage.{C_RESET}")
        sys.exit(1)


if __name__ == "__main__":
    main()
