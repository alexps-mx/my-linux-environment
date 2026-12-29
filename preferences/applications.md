# Application Preferences & Role Assignments

Documented from live environment variables, XDG defaults (`mimeapps.list`, `xdg-terminals.list`, `hyprland-portals.conf`), `keybinds.json`, `kdeglobals`, and Lucid Shell settings.

---

## 1. Preferred Application by Role

| Role | Primary / Active Choice | Secondary / Alternate Installed | How Invoked / Configured |
| --- | --- | --- | --- |
| **Desktop Shell** | Lucid Shell (`quickshell`) | — (`waybar`, `dunst`, `wofi` inactive) | `modules/autostart.lua` -> `launch-shell.sh` |
| **App Launcher** | Lucid Launcher | `wofi` (inactive) | Tap `Super` (`qs ipc call launcher toggle`), `Super+P` (commands) |
| **Terminal Emulator** | **WezTerm** (independent) | — (`kitty` pending removal, `konsole` unused) | `TERMINAL=wezterm`, `xdg-terminals.list`, `kdeglobals`, Dock pin, `Super+Return` -> `xdg-terminal-exec` |
| **Interactive Shell** | **GNU Bash** + Starship | **Fish** + Starship (used by Kitty) | Login shell `/usr/bin/bash`, `~/.bashrc` |
| **Terminal Multiplexer** | **Herdr** (`0.9.5`, unchanged) | — (`tmux` config removed, pkg pending removal) | CLI (`~/.config/herdr/config.toml`) |
| **Code / Text Editor** | **Neovim** (`0.13.0`) | `vim`, `nano` | CLI (`~/.config/nvim/init.lua`) |
| **File Manager (GUI)** | **KDE Dolphin** (sole file manager) | — (Lumen kept installed, portal & hotkey disabled) | `Super+E` -> Dolphin; `mimeapps.list` -> Dolphin; Dock pin -> Dolphin; `hyprland-portals.conf` -> `kde;gtk;gnome` |
| **File Manager (TUI)** | **Yazi** | — | CLI, Neovim (`<Space>y`/`<Space>Y`), Herdr (`prefix+y`) |
| **Web Browser** | **Mozilla Firefox** (Wayland) | — | Dock pin, `MOZ_ENABLE_WAYLAND=1`, Glass `0.88` |
| **Image / Media Viewer** | **Lucid Lens** | — | `mimeapps.list` sets `lucid.lens.desktop` for all 27 `image/*` MIME types |
| **System Monitor** | **htop** | — | `Ctrl+Shift+Esc` -> `special:sysmon` (`lucid.htop`) |
| **Screenshots & OCR** | **LucidShot** (`grim` + `slurp` + `tesseract` + `hyprpicker`) | — | `Print`, `Super+Print`, `Super+D`, `Super+Shift+T`, `Super+Shift+C` |
| **Screen Recording** | **wf-recorder** via Lucid | — | Lucid Control Centre (`recordCountdown=3`, `recordEncoder=auto`) |
| **Clipboard Manager** | **cliphist** + `wl-clipboard` via Lucid | — | `Super+V` -> Lucid Launcher clipboard |
| **Notifications** | **Lucid Notif** | `dunst` (masked in systemd) | `Super+N` panel + toasts |
| **Calculator** | **GNOME Calculator** | Lucid Launcher built-in calculator | Floating rule (`200x400`) + Glass `0.88` |
| **Phone Sync** | **KDE Connect** | — | Running daemon + Lucid integration |
| **Clock / Timers** | **Lucid Clock** | — | `Super+W` popup + standalone `lucid.clock` app (World zones: Mexico City, New York, Tokyo) |
| **AUR Helper** | **yay** | — | CLI |

---

## 2. XDG Defaults Summary

- **Terminal (`~/.config/xdg-terminals.list`):** `org.wezfurlong.wezterm.desktop`
- **FileChooser Portal (`~/.config/xdg-desktop-portal/hyprland-portals.conf`):** `org.freedesktop.impl.portal.FileChooser=kde;gtk;gnome`, `default=hyprland;gtk` (`lucid.portal` removed; falls back to `gtk` without `xdg-desktop-portal-kde`)
- **MIME Associations (`~/.config/mimeapps.list`):**
  - `inode/directory` -> `org.kde.dolphin.desktop`
  - All `image/*` (`png`, `jpeg`, `gif`, `webp`, `svg+xml`, `avif`, `heic`, `jxl`, `exr`, `dds`, etc.) -> `lucid.lens.desktop`
- **Dock Pinned Apps (`luciddocks/pinned.json`):** Firefox, Dolphin (`org.kde.dolphin`), WezTerm (`org.wezfurlong.wezterm`).
