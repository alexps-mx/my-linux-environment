# System Audit Report

**Audit Date:** 2026-12-28  
**Scope:** Strictly read-only inspection of the live Arch Linux + Hyprland + Lucid Shell environment.

---

## 1. Operating System & Kernel

| Property | Value | Verification Source |
| --- | --- | --- |
| **Distribution** | Arch Linux (`ID=arch`, `BUILD_ID=rolling`) | `/etc/os-release` |
| **Hostname** | `arch` | `uname -a` |
| **Kernel** | `Linux 7.3.11-arch1-2 #1 SMP PREEMPT_DYNAMIC Thu, 24 Dec 2026 19:23:27 +0000` | `uname -a` |
| **Architecture** | `x86_64` (64-bit, Little Endian) | `lscpu` |
| **Locale** | `en_US.UTF-8` | `env` (`LANG`) |
| **Total Installed Packages** | `794` (`126` explicit via `pacman -Qe`, `3` foreign/AUR via `pacman -Qm`) | `pacman -Q` |

---

## 2. Boot & Filesystem Configuration

| Property | Value | Verification Source |
| --- | --- | --- |
| **Kernel Command Line** | `root=PARTUUID=a4e640c0-f7a9-43b3-a994-4295956e68f8 zswap.enabled=0 rw rootfstype=ext4 console=uart,io,0x3f8 console=tty0` | `/proc/cmdline` |
| **Bootloader Type & Entries** | `UNKNOWN` (`/boot` mounted `vfat` with `fmask=0177,dmask=0077`; directory listing returned `Permission denied` without root; `efibootmgr` is installed, indicating UEFI boot) | `/etc/fstab`, `ls /boot` |
| **Root Partition (`/`)** | `/dev/vda2` (`UUID=b8f035db-e13b-4fa8-9319-aae34f0d0c9d`, `99G`, `ext4`, `rw,relatime`) | `/etc/fstab`, `lsblk` |
| **EFI / Boot Partition (`/boot`)** | `/dev/vda1` (`UUID=7AD2-C959`, `1G`, `vfat`, `fmask=0177,dmask=0077`) | `/etc/fstab`, `lsblk` |
| **Swap** | `/dev/zram0` (`2.9 GiB`, managed by `zram-generator 1.2.1-1`; `zswap.enabled=0` on kernel cmdline) | `lsblk`, `free -h`, `/proc/cmdline` |
| **Optical Drive** | `/dev/sr0` (`1024M rom`, virtual) | `lsblk` |

---

## 3. Hardware & Virtualization Platform

This environment currently runs inside a **full KVM/QEMU virtual machine** (virtualized PCIe Q35/ICH9 chipset with Virtio 1.0 paravirtual devices and SPICE guest integration).

| Subsystem | Observed Hardware / Device | Kernel Driver / Module | Source |
| --- | --- | --- | --- |
| **Hypervisor** | KVM (Full virtualization, VT-x passthrough) | — | `lscpu` |
| **CPU** | 4 vCPUs (`4` sockets × `1` core × `1` thread): `Intel(R) Core(TM) i7-8650U CPU @ 1.90GHz` (Skylake/Kaby Lake-R family 6 model 142, microcode `0xf6`) | — | `lscpu` |
| **RAM** | `5.7 GiB` total (`3.2 GiB` used, `2.5 GiB` available during audit) + `2.9 GiB` zram swap | `zram` | `free -h` |
| **Storage Controller** | Red Hat Virtio 1.0 block device (`1af4:1042`) + `100G` virtual disk `/dev/vda` + Virtio 1.0 filesystem (`1af4:105a`) | `virtio-pci` | `lspci -nnk`, `lsblk` |
| **GPU / Display Adapter** | Red Hat Virtio 1.0 GPU (`1af4:1050`, rev 01) exposed as `/dev/dri/card1` + `/dev/dri/renderD128` | `virtio-pci` (DRM backend, GL 3.2, FP16, explicit sync supported) | `lspci -nnk`, `hyprctl systeminfo` |
| **Audio Controller** | Intel 82801I (ICH9 Family) HD Audio Controller (`8086:293e`, rev 03) | `snd_hda_intel` | `lspci -nnk` |
| **Network Controller** | Red Hat Virtio 1.0 network device (`1af4:1041`, rev 01) | `virtio-pci` | `lspci -nnk` |
| **USB / Console / Misc** | QEMU XHCI (`1b36:000d`), Virtio console (`1af4:1043`), Virtio balloon (`1af4:1045`), Virtio RNG (`1af4:1044`) | `xhci_hcd`, `virtio-pci` | `lspci -nnk` |

### Installed Graphics Driver Packages

Although the VM currently renders via `mesa 1:26.3.3-1` (Virtio DRM), multiple bare-metal GPU drivers are installed (likely from Arch install presets or multi-hardware readiness):
- **Active Userspace Stack:** `mesa 1:26.3.3-1`, `vulkan-icd-loader 1.4.370.0-1`, `vulkan-mesa-implicit-layers 1:26.3.3-1`.
- **Installed Bare-Metal Drivers (unused in VM):** `vulkan-intel`, `vulkan-radeon`, `vulkan-nouveau`, `intel-media-driver`, `libva-intel-driver`, `libvpl`, `vpl-gpu-rt`, `xf86-video-amdgpu`, `xf86-video-ati`, `xf86-video-nouveau`, `linux-firmware-{amd,amdgpu,intel,nvidia}`.
- **Not Installed:** `mesa-utils` (`glxinfo` unavailable), `vulkan-tools` (`vulkaninfo` unavailable).

---

## 4. Display Server, Session & Monitor

| Property | Value | Verification Source |
| --- | --- | --- |
| **Display Manager** | SDDM (`sddm.service`, theme `lucid` in `/etc/sddm.conf`, greeter env in `/etc/sddm.conf.d/lucid-greeter.conf`) | `systemctl`, `/etc/sddm.conf*` |
| **Session Manager** | `uwsm 0.28.0-1` (`wayland-wm@hyprland.desktop.service`) invoking `/usr/bin/start-hyprland` -> `Hyprland --watchdog-fd 4` | `ps`, `systemctl --user` |
| **Session Type** | Native Wayland (`XDG_SESSION_TYPE=wayland`, `WAYLAND_DISPLAY=wayland-1`) + rootless `Xwayland :1` | `env`, `ps` |
| **Compositor** | `Hyprland 0.57.2` (commit `11cbc6c577b84ffb1edf4df3fc5b6128c3ae6947`) with `Hyprgraphics 0.8.0`, `Hyprutils 0.14.5`, `Hyprcursor 0.1.14`, `Hyprlang 0.6.8`, `Aquamarine 0.16.0` | `hyprctl version` |
| **Loaded Hyprland Plugin** | `dynamic-cursors` v0.1 by Virt (`~/.local/share/lucid/plugins/dynamic-cursors.so`) | `hyprctl plugin list` |
| **Desktop Shell** | Lucid Shell `1.21.2` running on `quickshell 0.3.2-1` (plus `qs -p ~/.config/quickshell/lumen.qml` portal daemon) | `ps`, `~/.config/quickshell/VERSION` |
| **Active Monitor** | `Virtual-1` (ID 0): `Red Hat, Inc. QEMU Monitor`, `1280x800@74.994Hz` at `0,0`, scale `1`, transform `0`, `XRGB8888`, sRGB, `320x200 mm`, reserved `0 47 0 0` (top 47px reserved for Lucid bar), hardware cursors enabled, VRR off, HDR unsupported | `hyprctl monitors all` |

---

## 5. Audio System

- **Stack:** PipeWire `1.6.12` (`pipewire.service`) + PipeWire-Pulse (`pipewire-pulse.service`) + WirePlumber `0.5.21` (`wireplumber.service`) + `pipewire-alsa` + `pipewire-jack` + `gst-plugin-pipewire`.
- **Active Audio Hardware (`wpctl status`):**
  - Device `44`: `Built-in Audio` (`alsa`)
  - Default Sink `51`: `Built-in Audio Analog Stereo` (volume `1.00`)
  - Default Source `52`: `Built-in Audio Analog Stereo`
- **Observed Active Audio Clients:** `xdg-desktop-portal`, `WirePlumber`, `xdg-desktop-portal-hyprland`, `quickshell` (Lucid media/audio widgets), `Firefox`, `pactl` (Lucid audio monitor subprocess).

---

## 6. Networking & Bluetooth

- **Network Manager:** `NetworkManager 1.58.1-3` (`NetworkManager.service`, `NetworkManager-dispatcher.service`, `NetworkManager-wait-online.service` enabled) + `nm-applet` running in user session.
- **Active Interface:** `enp1s0` (Virtio Ethernet, `connected` via `Wired connection 1`, IPv4 `192.168.122.63/24`, IPv6 link-local `fe80::85b3:d59:7356:29ea/64`).
- **Wi-Fi / WWAN:** Hardware `missing` (VM guest); `wpa_supplicant` installed.
- **Bluetooth:** `bluez`, `bluez-utils`, `bluez-obex` installed, but `bluetooth.service` is **not enabled/running** and no Bluetooth adapter exists in the VM. Lucid's `~/.config/quickshell/Bt.qml` was locally patched to guard against hanging `bluetoothctl` calls when `bluetoothd` is absent.
- **SSH Daemon:** `sshd.service` is enabled and actively running.

---

## 7. Input Devices

Observed via `hyprctl devices`:
- **Keyboards:**
  - `at-translated-set-2-keyboard` (`main: yes`, `numLock: yes`, `capsLock: no`, layout `us`, options `grp:alt_shift_toggle`)
  - `power-button` (`main: no`, layout `us`, options `grp:alt_shift_toggle`)
- **Pointers / Mice:**
  - `qemu-qemu-usb-tablet` (speed `0.0`, scroll factor `-1.00`)
  - `imexps/2-generic-explorer-mouse` (speed `0.0`, scroll factor `-1.00`)
  - `spice-vdagent-tablet` (speed `0.0`, scroll factor `-1.00`)
- **Touch / Tablets / Switches:** None detected in VM.

---

## 8. Relevant Session Environment Variables

Verified from live `env` and `~/.config/hypr/modules/env.lua` / `modules/lumen.lua`:

| Variable | Value | Defined By |
| --- | --- | --- |
| `XDG_SESSION_TYPE` | `wayland` | Display/Session manager |
| `XDG_CURRENT_DESKTOP` | `Hyprland` | `uwsm` / `hyprland.desktop` |
| `XDG_SESSION_DESKTOP` | `Hyprland` | Session manager |
| `XDG_BACKEND` | `wayland` | Session manager |
| `XDG_MENU_PREFIX` | `hyprland-` | `uwsm` / Hyprland |
| `WAYLAND_DISPLAY` | `wayland-1` | Hyprland |
| `DISPLAY` | `:1` | Xwayland |
| `QT_QPA_PLATFORMTHEME` | `qt6ct` | `~/.config/hypr/modules/env.lua` |
| `GTK_USE_PORTAL` | `1` | `~/.config/hypr/modules/lumen.lua` |
| `MOZ_ENABLE_WAYLAND` | `1` | Session environment |
| `XCURSOR_THEME` | `lucid-cursors` | `~/.config/hypr/modules/env.lua` |
| `XCURSOR_SIZE` | `28` | `~/.config/hypr/modules/env.lua` |
| `HYPRCURSOR_THEME` | `lucid-cursors` | `~/.config/hypr/modules/env.lua` |
| `HYPRCURSOR_SIZE` | `28` | `~/.config/hypr/modules/env.lua` |
| `QS_ICON_THEME` | `FairyWren_Dark` | `~/.config/hypr/modules/env.lua` |
| `TERMINAL` | `wezterm` | `~/.config/hypr/modules/env.lua` |
| `SHELL` | `/usr/bin/bash` | User account (`/etc/passwd`) |
| `LANG` | `en_US.UTF-8` | System locale |
| `STARSHIP_SHELL` | `bash` | `~/.bashrc` (`eval "$(starship init bash)"`) |
| `PATH` | Includes `~/.local/bin` and `~/.gemini/antigravity-cli/bin` | `~/.bash_profile`, `~/.bashrc` |
