# Xeno OS — Hardware & Wireless Driver Subsystem (`v10.0-beta`)

> **Status: BETA (`10.0-beta`)** — In-tree wireless modules are verified inside the staged XanMod kernel package (`kernel/cache/`) and `rootfs/usr/lib/modules/6.12.10-x64v2-xeno1-xanmod1/`. Matching `linux-headers-6.12.10-x64v2-xeno1-xanmod1`, `/lib/modules/6.12.10-x64v2-xeno1-xanmod1/build`, and compiled out-of-tree `88XXau.ko` (`/lib/modules/6.12.10-x64v2-xeno1-xanmod1/kernel/drivers/net/wireless/88XXau.ko`) are verified present in `rootfs/`.

This directory contains configuration, helper scripts, and documentation for Xeno OS hardware drivers, focusing on wireless packet injection and cross-chipset compatibility.

---

## 1. In-Tree Drivers (Custom XanMod Kernel)

The XanMod kernel (`kernel/build-kernel.sh` targeting `6.12.10-xanmod1` with `kernel/configs/xeno.config.fragment`) compiles and packages in-tree Linux wireless support (`CONFIG_WLAN=y`). The following modules have been **verified present** in `rootfs/usr/lib/modules/6.12.10-x64v2-xeno1-xanmod1/`:

| Chipset Family | In-Tree Driver Module(s) | Injection / Monitor Role |
|---|---|---|
| **Intel Dual-Band / Wi-Fi 6/6E/7** | `iwlwifi`, `iwlmvm`, `iwldvm` | Standard STA / AP (Hardware-restricted Injection) |
| **Atheros 802.11n (USB / PCIe)** | `ath9k`, `ath9k_htc` (AR9271) | Native Packet Injection & Monitor Mode |
| **Atheros 802.11ac (PCIe)** | `ath10k_core`, `ath10k_pci` | Monitor Mode & Frame Injection |
| **MediaTek 802.11ac/ax** | `mt76`, `mt76x2u`, `mt76x0u`, `mt7921e` | Monitor Mode & Active Injection |
| **Realtek Modern PCIe / USB** | `rtw88_core`, `rtw89_core`, `rtl8xxxu` | Monitor Mode Support |
| **Realtek Legacy USB** | `rtl8187` | Frame Injection & Monitor Mode (with legacy patch) |
| **Broadcom FullMAC** | `brcmfmac`, `brcmutil` | Standard Operational Modes |
| **Ralink / ZyDAS Legacy USB** | `rt2800usb`, `zd1211rw` | Frame Injection & Monitor Mode (with legacy patch) |

### Kernel Patches Applied (`kernel/patches/`):
- `0001-mac80211-injection-sequence-and-qos.patch`: Preserves sequence numbers, sets `IEEE80211_TX_CTL_NO_ACK` on injected frames (when `MONITOR_FLAG_COOK_FRAMES` is unset), and skips QoS header overwrite for monitor interfaces.
- `0002-cfg80211-allow-monitor-channel-change.patch`: Allows `cfg80211_set_monitor_channel` even when non-monitor virtual interfaces are present.
- `0003-legacy-usb-wifi-injection-helpers.patch`: Patches `zd1211rw` (`zd_mac.c`) and `rtl8187` (`dev.c`) for monitor RX filtering/signal reporting and monitor fragmented frame TX.

---

## 2. Out-of-Tree Wi-Fi Injection Adapters (`rtl8812au`)

Specialized USB Wi-Fi adapters based on the Realtek `rtl8812au` / `rtl8821au` chipset family require the out-of-tree `aircrack-ng/rtl8812au` driver (`88XXau`).

### Automated Driver Installation

Run the out-of-tree driver installer inside a booted Xeno OS environment or against a target RootFS:

```bash
sudo bash drivers/install-oot-wifi.sh
```

To target a specific root filesystem directory:
```bash
sudo env XENO_ROOTFS="/path/to/rootfs" bash drivers/install-oot-wifi.sh
```

What `drivers/install-oot-wifi.sh` actually does:
1. Installs compilation prerequisites (`dkms`, `build-essential`, `git`, `bc`, and matching `linux-headers`) via `apt-get`.
2. Clones or fast-pulls `https://github.com/aircrack-ng/rtl8812au.git` into `cache/downloads/drivers/rtl8812au` (cached on disk).
3. On a **booted host** (`XENO_ROOTFS` unset): builds and installs via `make dkms_install` (falling back to `make && make install`).
4. In **chroot mode** (`XENO_ROOTFS` set): mounts `/dev`, `/proc`, `/sys`, and `/etc/resolv.conf` via [`scripts/lib-chroot.sh`](../scripts/lib-chroot.sh) with cleanup on exit, verifies `/lib/modules/$KVER/build` or `/usr/src/linux-headers-$KVER` inside chroot, and runs `make && make install && depmod -a $KVER` directly (not DKMS).

> **Note**: In `rootfs/`, `88XXau.ko` is built and indexed via `depmod -a 6.12.10-x64v2-xeno1-xanmod1` (`modinfo -k 6.12.10-x64v2-xeno1-xanmod1 -n 88XXau` resolves to `/lib/modules/6.12.10-x64v2-xeno1-xanmod1/kernel/drivers/net/wireless/88XXau.ko`).

---

## 3. Kernel Deb Package Validation Gate

Before installing custom kernel packages or building out-of-tree modules, validate the staged `.deb` packages in `kernel/cache/`:

```bash
bash kernel/validate-kernel-deb.sh kernel/cache
```

This verification gate checks:
- `CONFIG_WLAN=y`, `CONFIG_CFG80211=[ym]`, `CONFIG_MAC80211=[ym]`, and at least one major in-tree WLAN driver family (`ATH9K|IWLWIFI|RTW88|MT76_CORE|BRCMFMAC`).
- Preemption (`CONFIG_PREEMPT(_BUILD|_DYNAMIC|_LAZY)?=[ym]`) and 1000Hz timer (`CONFIG_HZ(_1000=y|=1000)`), plus informational `CONFIG_NTSYNC` check.
- At least `500` kernel modules without `.dpkg-new` corruption (verified: **6,549 modules** in `kernel/cache/linux-image-6.12.10-x64v2-xeno1-xanmod1_1.0_amd64.deb`).

---

## 4. Post-Boot Wireless Verification

To inspect wireless interfaces, monitor mode creation, and injection on a booted system:

```bash
# Check loaded module
lsmod | grep -E "88XXau|ath9k|mt76|rtw88|iwlwifi"

# Run automated Xeno WiFi diagnostic helper
sudo xeno-wifi-monitor doctor

# Start monitor mode on wlan0
sudo xeno-wifi-monitor start wlan0
```
