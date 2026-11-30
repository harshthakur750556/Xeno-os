```
 ░█──░█ ░█▀▀▀ ░█▄─░█ ░█▀▀█ ── ░█▀▀█ ░█▀▀▀
 ─░█░█─ ░█▀▀▀ ░█░█░█ ░█──█ ── ░█──█ ░▀▀▀█
 ░█──░█ ░█▄▄▄ ░█──▀█ ░█▄▄█ ── ░█▄▄█ ░█▄▄█
```

# Xeno OS — `v10.0-beta` (Beta Version)

> **Current Status: BETA (`10.0-beta`)**
>
> This repository is in **Beta (`v10.0-beta`)** and connected to `https://github.com/harshthakur750556/Xeno-os.git`. RootFS packages, `88XXau` Wi-Fi injection driver, desktop GPU detection, security command center (`xeno-sec`), adaptive low-RAM SquashFS safeguards, and cloud GitHub Actions build workflows ([`build-kernel.yml`](.github/workflows/build-kernel.yml), [`build-iso.yml`](.github/workflows/build-iso.yml), and [`auto-iso-release.yml`](.github/workflows/auto-iso-release.yml)) are in place. The verified cloud Beta ISO (`iso/output/BETA VERSION/xeno_os-10.0-beta.iso`, `1018 MiB`, SHA256 `61c89c0c0f952876ac929fd951d28d1db7034d0a82d57139f8bcce3cc3c7db42`) has been downloaded locally, checksum-verified (`sha256sum -c`), and live-booted via `bash run-qemu.sh --terminal`.

---

## Overview (Verified Against Current Repository)

Xeno OS is an Ubuntu 24.04 LTS (`noble`) derivative configured around:

- **Custom XanMod Kernel (`6.12.10-x64v2-xeno1-xanmod1`)**: Built via [`kernel/build-kernel.sh`](kernel/build-kernel.sh) with [`kernel/configs/xeno.config.fragment`](kernel/configs/xeno.config.fragment) and three wireless injection patches in [`kernel/patches/`](kernel/patches/):
  - `0001-mac80211-injection-sequence-and-qos.patch`
  - `0002-cfg80211-allow-monitor-channel-change.patch`
  - `0003-legacy-usb-wifi-injection-helpers.patch`
  - Verified kernel config options in staged `kernel/cache/linux-image-6.12.10-x64v2-xeno1-xanmod1_1.0_amd64.deb`: `CONFIG_WLAN=y`, `CONFIG_CFG80211=y`, `CONFIG_MAC80211=y`, `CONFIG_PREEMPT=y`, `CONFIG_PREEMPT_BUILD=y`, `CONFIG_HZ_1000=y`, `CONFIG_HZ=1000`, `CONFIG_NTSYNC=y`, and **6,549** kernel modules. Matching `linux-headers-6.12.10-x64v2-xeno1-xanmod1` is installed inside `rootfs/`.
- **Display & Desktop Environment**:
  - Wayland compositor: **Hyprland** (`/usr/bin/Hyprland`), launched via [`rootfs/usr/bin/xeno-start-hyprland`](rootfs/usr/bin/xeno-start-hyprland) with autologin on `tty1` / `ttyS0`.
  - Dynamic GPU selection: bare-metal Intel (`iHD`), AMD (`radeonsi`), and loaded NVIDIA (`nvidia_drm`) run hardware-accelerated; VMs (`systemd-detect-virt`), `nomodeset`/`xeno.safegraphics=1`, missing `/dev/dri`, or early bare-metal compositor crashes (<5s) engage Mesa `kms_swrast`/`llvmpipe` fallback.
  - Native Wayland UI in [`rootfs/home/xeno/.config/hypr/hyprland.conf`](rootfs/home/xeno/.config/hypr/hyprland.conf): `swaybg`, `waybar`, `mako`, `wofi`, `kitty`, `fastfetch`, and `polkit-kde-authentication-agent-1`.
  - Experimental Bun/TypeScript IPC shell (`app.ts`, `Bar.ts`, `Launcher.ts`, `Notifications.ts`, `state.ts`) located in [`desktop/shell/`](desktop/shell/) and deployed under `/usr/lib/xeno/shell/` (currently backed by local `libs/astal` mock shims; `Notifications.ts` HTTP server binds strictly to `127.0.0.1:5050`).
- **Memory & Storage**: `systemd-zram-generator` configured at `/etc/systemd/zram-generator.conf.d/zram0.conf` (`zram-size = ram / 2`, `compression-algorithm = zstd`) and `vm.max_map_count=1048576` in `/etc/sysctl.d/10-map-count.conf`.
- **Hybrid Package Pinning & Kali-Grade Security Stack**:
  - Ubuntu 24.04 (`noble`) base with `kali-rolling` repository pinned conservatively (`Pin-Priority: 100`) in [`overlay/etc/apt/preferences.d/kali-pinning`](overlay/etc/apt/preferences.d/kali-pinning) and `--no-upgrade` pure-data installs (preventing Kali `base-files`/`libc6` usrmerge collisions with Ubuntu 24.04).
  - Pre-installed native cybersecurity & pentesting tools in `rootfs/usr/bin/` (`xeno-sec status` verifies zero missing native tools): `nmap`, `masscan`, `arp-scan`, `netdiscover`, `tcpdump`, `tshark`, `socat`, `aircrack-ng`, `aireplay-ng`, `hcxdumptool`, `hcxpcapngtool`, `reaver`, `wifite`, `macchanger`, `iw`, `sqlmap`, `gobuster`, `ffuf`, `nikto`, `mitmproxy`, `john`, `hashcat`, `hydra`, `bettercap`, `searchsploit` (`exploitdb`), `binwalk`, `exiftool`, `steghide`, `radare2`, `gdb`, `fls` (`sleuthkit`), `yara`, `tor`, `proxychains4`, `bwrap`, `podman`, `distrobox`, plus `/usr/share/wordlists/rockyou.txt` (`134M`).
  - [`overlay/usr/bin/xeno-sec`](overlay/usr/bin/xeno-sec) (`Super+K` in Hyprland): interactive cybersecurity command center with `status`, `menu [--wofi]`, `wifi-lab` (`mac80211_hwsim`), `opsec` (MAC randomization + `XENO_TOR` transparent proxy), `engage` workspaces, `wordlists`, and isolated Kali Rolling container shell (`xeno-sec kali-shell` via `distrobox` + `podman` for binary tools like `responder`, `netexec`, `msfconsole`).
- **Cloud ISO & Kernel CI/CD (`.github/workflows/`)**:
  - [`build-kernel.yml`](.github/workflows/build-kernel.yml): Monthly (`cron: '0 2 1 * *'`), manual, and kernel-path push-triggered XanMod kernel build pinned to `ubuntu-24.04`, with aggressive runner disk pruning, `CONFIG_WERROR=n`/`CONFIG_DRM_WERROR=n`, `INSTALL_MOD_STRIP=1`, and `.deb` validation gate.
  - [`build-iso.yml`](.github/workflows/build-iso.yml): Reusable (`workflow_dispatch` + `workflow_call`) cloud builder for Stage 7 SquashFS (`ZSTD L19`, `1M` blocks) + ISO Level 3 generation + headless QEMU boot smoke check (auto-splitting ISOs >2 GiB for GitHub Releases and embedding `<!-- xeno-build-meta: kernel=... os_hash=... -->` release metadata). [`scripts/auto-build.sh`](scripts/auto-build.sh) also inspects `MemAvailable` in `/proc/meminfo` to scale local SquashFS threads/memory/compression safely.
  - [`auto-iso-release.yml`](.github/workflows/auto-iso-release.yml): Smart ISO release orchestrator that triggers ONLY when `Build Xeno OS Kernel` succeeds (`workflow_run`), on monthly (`0 5 1 * *`) / weekly Sunday (`0 4 * * 0`) schedules, or on `iso/version.txt` version bumps—never on every normal commit. Its `evaluate_readiness` gate compares `kernel-*` release tags and the OS-input git tree SHA (`overlay/`, `desktop/`, `drivers/`, ISO scripts) against the last ISO release and skips building cleanly if nothing changed.
  - [`run-qemu.sh`](run-qemu.sh): Auto-detects `/dev/kvm` acceleration and scales guest RAM safely from host `MemAvailable` (`--terminal` / `--gui`).

---

## Verified Repository Layout

```text
Xeno-os/
├── .editorconfig                  # Formatting rules (UTF-8, LF, 4-space sh, 2-space web/yaml)
├── .gitignore                     # Ignores rootfs/, cache/, build/ISO binaries, node_modules
├── .github/workflows/
│   ├── auto-iso-release.yml       # Smart kernel/schedule/version-gated ISO auto-release
│   ├── build-iso.yml              # Reusable cloud Stage 7 SquashFS ZSTD L19 + ISO Level 3 CI
│   ├── build-kernel.yml           # Automated XanMod kernel build & release pipeline (cron 1st/mo)
│   └── ci.yml                     # Shell, Python, TypeScript, and E2E CI checks
├── CHANGELOG.md                   # Revision history + validated audit errata
├── README.md                      # This validated Beta status & repository guide
├── Temp.md                        # Archived July 2026 audit report (historical; superseded)
├── xorriso-wrapper.sh             # ISO Level 3 xorriso wrapper
├── desktop/                       # Desktop theme tokens, env helper, assets & shell source
├── overlay/                       # Tracked system config, xeno-* scripts & xeno-sec stack
├── drivers/
│   ├── README.md                  # Wireless & OOT driver documentation
│   └── install-oot-wifi.sh        # RTL8812AU OOT driver builder (host DKMS / chroot make)
├── iso/
│   ├── version.txt                # Structured release tier manifest (10.0-beta)
│   └── output/BETA VERSION/       # Local ISO output dir (or build in cloud via build-iso.yml)
├── kernel/
│   ├── build-kernel.sh            # XanMod 6.12.10-xanmod1 kernel + patch builder
│   ├── validate-kernel-deb.sh     # Post-build .deb validation gate
│   ├── cache/                     # Staged XanMod 6.12.10 .debs (passes validate-kernel-deb.sh)
│   ├── configs/xeno.config.fragment
│   └── patches/                   # 3 mac80211/cfg80211/zd1211rw/rtl8187 injection patches
├── scripts/
│   ├── auto-build.sh              # 9-stage ISO packaging pipeline (OOM-safe SquashFS + GRUB)
│   ├── bootstrap-rootfs.sh        # Reproducible Ubuntu 24.04 + Kali profile debootstrap
│   ├── lib-chroot.sh              # Safe chroot bind-mount/unmount helpers
│   ├── sync-rootfs-overlay.sh     # Syncs tracked overlay/, desktop/ & scripts to $XENO_ROOTFS
│   ├── test-qemu-boot.sh          # Headless QEMU ISO boot smoke-test runner
│   ├── xeno-reaper.py             # 6-module Python diagnostic, tuning & insights engine
│   └── xeno-reaper.sh             # Master lifecycle/chroot/build/diagnostics CLI
├── tests/                         # E2E & adversarial simulation test suite (73 tests)
└── rootfs/                        # Target Ubuntu 24.04 + Xeno OS root filesystem tree
```

---

## Known Remaining Beta Items

1. **Interactive Terminal & Cloud ISO Build Ready**: Run `bash run-qemu.sh --terminal` (or `--gui`) locally against the verified `iso/output/BETA VERSION/xeno_os-10.0-beta.iso`, or trigger [`build-iso.yml`](.github/workflows/build-iso.yml) / [`auto-iso-release.yml`](.github/workflows/auto-iso-release.yml) for new ZSTD L19 cloud builds.
2. **Optional Runtimes**: `ollama` (`/usr/local/bin/ollama`) and `waydroid` remain opt-in (`sudo xeno-install ai`). Out-of-tree `88XXau` (`rtl8812au`) IS now compiled and indexed inside `rootfs/lib/modules/6.12.10-x64v2-xeno1-xanmod1/kernel/drivers/net/wireless/88XXau.ko`.
3. **Experimental Astal Shell UI**: `desktop/shell/` currently uses local in-memory `libs/astal` mock shims for IPC testing; native Wayland desktop bars/notifications/launcher are served by `waybar`, `mako`, and `wofi`.

---

## Verified Local Checks

```bash
# Validate staged XanMod kernel .deb packages
bash kernel/validate-kernel-deb.sh kernel/cache

# Run 16-point Xeno Insights audit against rootfs/
python3 scripts/xeno-reaper.py --insights

# Run TypeScript type-check on desktop shell
(cd desktop/shell && ./node_modules/.bin/tsc --noEmit)

# Run 73-test E2E & adversarial suite
python3 tests/run_tests.py
```

---

## Target Release Tiers

| Tier | Version | Status | Notes |
|---|---|---|---|
| **Beta** | `10.0-beta` | **Active (Cloud-Built & QEMU-Verified)** | `xeno_os-10.0-beta.iso` (`1018 MiB`, ZSTD L19) verified via SHA256 + live QEMU terminal boot (`run-qemu.sh --terminal`). |
| **Alpha** | `0.0-alpha` | Uninitialized | Experimental rolling channel (`auto-build.sh --alpha`). |
| **Omega** | `0.0-omega` | Uninitialized | Planned production release channel (`auto-build.sh --omega`). |
