# Services, Autostart & Background Processes Audit

**Audit Date:** 2026-12-28

---

## 1. Enabled System Services (`systemctl list-unit-files --state=enabled`)

| Unit | State | Running | Purpose | Notes |
| --- | --- | --- | --- | --- |
| `sddm.service` | enabled | **yes** | Simple Desktop Display Manager | Uses `lucid` theme (`/etc/sddm.conf`) |
| `NetworkManager.service` | enabled | **yes** | Network connection daemon | Manages `enp1s0` Ethernet |
| `NetworkManager-dispatcher.service` | enabled | on-demand | Network event dispatcher | — |
| `NetworkManager-wait-online.service` | enabled | oneshot | Wait for network at boot | — |
| `sshd.service` | enabled | **yes** | OpenSSH server daemon | Listening on VM |
| `systemd-timesyncd.service` | enabled | **yes** | NTP clock synchronization | — |
| `getty@.service` | enabled | active (`serial-getty@ttyS0`) | Console TTY login | Kernel cmdline includes `console=uart,io,0x3f8 console=tty0` |
| `fstrim.timer` | enabled | timer | Periodic SSD/block discard trim | — |
| `remote-fs.target` | enabled | target | Remote filesystems mount target | — |
| `systemd-{factory-reset,pcrextend,storage-block,storage-fs,sysext,sysupdate,userdbd}.socket` | enabled | sockets | Standard Arch systemd sockets | — |

### Other Active System Services (Socket/D-Bus/Static Activated)
- `accounts-daemon.service` (user account info for SDDM & Lucid)
- `dbus-broker.service` (system D-Bus)
- `polkit.service` (authorization manager)
- `spice-vdagentd.service` (VM SPICE guest daemon)
- `systemd-journald.service`, `systemd-logind.service`, `systemd-udevd.service`, `systemd-userdbd.service`
- `udisks2.service` (disk management)
- `upower.service` (power management daemon)
- `user@1000.service` (user systemd instance for `alexps-mx`)

### Notable Disabled System Services
- `bluetooth.service`: Installed (`bluez`), **not enabled / not running** (no Bluetooth adapter in VM).

---

## 2. User Systemd Units (`systemctl --user`)

### Enabled User Units
| Unit | State | Running | Purpose |
| --- | --- | --- | --- |
| `wireplumber.service` | enabled | **yes** | PipeWire session manager |
| `pipewire.socket` -> `pipewire.service` | enabled | **yes** | PipeWire audio/video server |
| `pipewire-pulse.socket` -> `pipewire-pulse.service` | enabled | **yes** | PulseAudio compatibility daemon |
| `p11-kit-server.socket` | enabled | socket | PKCS#11 crypto proxy |
| `systemd-ptybrokerd.socket` | enabled | socket | systemd PTY broker |
| `systemd-storage-fs.socket` | enabled | socket | systemd user storage socket |

### Masked User Units (`~/.config/systemd/user/`)
| Unit | Target | Reason |
| --- | --- | --- |
| `dunst.service` | `/dev/null` | Masked by Lucid Shell setup so `dunst` never claims `org.freedesktop.Notifications` over Lucid's `lucidnotif` |

### Active User Session Units (Running During Audit)
| Unit | Purpose |
| --- | --- |
| `wayland-wm@hyprland.desktop.service` | `uwsm`-managed Hyprland Wayland session |
| `wayland-session-bindpid@527.service` | Binds graphical session target to login process |
| `dbus-broker.service` | User D-Bus broker |
| `dconf.service` | GNOME/GTK dconf settings database |
| `xdg-desktop-portal.service` | XDG Desktop Portal frontend |
| `xdg-desktop-portal-hyprland.service` | Hyprland screencast/screenshot portal |
| `xdg-desktop-portal-gtk.service` | GTK portal fallback |
| `xdg-document-portal.service` & `xdg-permission-store.service` | Portal document/permission services |
| `gvfs-daemon.service`, `gvfs-metadata.service`, `gvfs-udisks2-volume-monitor.service` | Virtual filesystem & removable media mounts |
| `at-spi-dbus-bus.service` | Accessibility D-Bus |
| `spice-vdagent.service` | VM SPICE user session agent (`spice-vdagent -x`) |
| `app-nm\x2dapplet@autostart.service` | NetworkManager tray applet (via `/etc/xdg/autostart/nm-applet.desktop`) |
| `app-org.kde.kdeconnect.daemon@autostart.service` | KDE Connect daemon (via `/etc/xdg/autostart/org.kde.kdeconnect.daemon.desktop`) |

---

## 3. Hyprland Autostart & Startup Configuration

### A. Active Hyprland Startup (`~/.config/hypr/modules/autostart.lua`)
Triggered on `hyprland.start`:
1. `awww-daemon` — starts the Wayland wallpaper daemon.
2. `~/.config/hypr/scripts/cursor-plugin.sh ensure` — checks ABI match against installed Hyprland headers (rebuilds if needed) and loads `~/.local/share/lucid/plugins/dynamic-cursors.so` via `hyprctl plugin load`.
3. `~/.config/lucid/launch-shell.sh` (fallback `quickshell`) — selects Qt RHI backend (OpenGL on Mesa/Virtio; Vulkan only on NVIDIA ≥555), trims unused NVIDIA EGL ICDs, spawns a delayed background `sync-sddm.sh --missing`, and executes `quickshell`.
4. Commented out (inactive): `waybar`, `swaync`.

### B. Lucid Settings Startup (`~/.config/hypr/lucid-startup.lua`)
- `xdg = false` (XDG autostart is instead handled by `uwsm`'s systemd session target, which started `nm-applet` and `kdeconnectd`).
- `env = {}` (empty; env vars are set in `modules/env.lua`).
- `apps = {}` (no user login apps added in Lucid Settings > Startup).

### C. System XDG Autostart (`/etc/xdg/autostart/`)
- `at-spi-dbus-bus.desktop` (active)
- `nm-applet.desktop` (active)
- `org.kde.kdeconnect.daemon.desktop` (active)
- `spice-vdagent.desktop` (active)
- `baloo_file.desktop` (installed, not running in `ps`)
- `polkit-kde-authentication-agent-1.desktop` (installed, not running in `ps`; Lucid provides `lucidpolkit`)
- `~/.config/autostart/`: Does not exist.

---

## 4. Background Subprocesses Managed by Lucid Shell (`quickshell`)

Observed in `ps -u alexps-mx`:
- `quickshell` (PID `620`): Main Lucid Shell compositor layer surfaces (bar, dock, desktop widgets, launcher, notifications, OSD, polkit, switcher, lockscreen).
- `qs -p ~/.config/quickshell/lumen.qml` (PID `781`) + Python helper (PID `867`): Background Lumen file-chooser portal daemon (`org.freedesktop.impl.portal.FileChooser=lucid`).
- `wl-paste --type image --watch cliphist store` (PID `1120`) and `wl-paste --type text --watch cliphist store` (PID `1122`): Clipboard history watchers spawned by Quickshell.
- `gdbus monitor --system --dest org.freedesktop.login1` (PID `918`): Lock/sleep session monitor.
- `gsettings monitor org.gnome.desktop.interface icon-theme` (PID `926`): Icon theme watcher.
- `pactl subscribe` (PID `933` via wrapper shell): Live PulseAudio/PipeWire audio event watcher.
- `udevadm monitor --udev --subsystem-match=usb/usb` (PID `956`): USB plug/unplug toast watcher.
- `nmcli monitor` (PID `974`): Network state watcher.
- `python3 ~/.config/quickshell/...` (PID `1157`): Lucid helper worker.
