# Applications & Software Audit

**Audit Date:** 2026-12-28  
**Snapshot Totals:** 126 explicitly installed `pacman` packages (`packages/explicit-pacman.txt`), 3 AUR/foreign packages (`packages/aur-packages.txt`), 794 total `pacman` packages (`packages/all-packages-snapshot.txt`), 0 Flatpak apps (`flatpak` not installed), plus several non-pacman tools installed under `~/` and `~/.local/bin/`.

---

## 1. Status Classification Key

- **Essential (Active):** Actively running or core to daily workflow and environment reproduction.
- **Optional (Active / Configured):** Installed, configured, and used selectively or as secondary tool.
- **Installed (Inactive / Superseded):** Installed on disk, not running, or superseded by Lucid Shell / another preferred tool.
- **VM-Specific:** Present specifically because this Arch install currently runs as a KVM/QEMU/SPICE guest.

---

## 2. Desktop Shell, Compositor & Core Utilities

| Application | Purpose | Version | Source | Config Location | Theme / Visuals | Status |
| --- | --- | --- | --- | --- | --- | --- |
| **Hyprland** | Dynamic tiling Wayland compositor (Lua config) | `0.57.2-5` | pacman (`extra`) | `~/.config/hypr/` | Border colors from `~/.cache/quickshell/matugen.json`, rounding `16`, blur `9x3`, gaps `2/16` | **Essential (Active)** |
| **hypr-dynamic-cursors** | Hyprland cursor tilt & tap-Ctrl magnify plugin | `v0.1` | Compiled locally (`cursor-plugin.sh`) -> `~/.local/share/lucid/plugins/dynamic-cursors.so` | `~/.config/hypr/modules/plugins.lua`, `lucid-settings.lua` | Tilt limit `4500`, 4× magnify on Ctrl tap | **Essential (Active)** |
| **Lucid Shell (Quickshell)** | Complete Wayland desktop shell (bar, dock, launcher, notifications, lockscreen, OSD, widgets, polkit, settings, Lumen, Lens, Clock, Print) | Lucid `1.21.2` (`5ce4e7d`) / `quickshell 0.3.2-1` | Git clone `~/lucid` -> `~/.config/quickshell/` + pacman `quickshell` | `~/.config/quickshell/`, `~/.config/lucid/` | `high-contrast-wb` dark, `Google Sans Flex`, `uiScale=0.9`, blur `0.5` | **Essential (Active)** |
| **SDDM** | Graphical display manager / login screen | `0.21.0-7` | pacman | `/etc/sddm.conf`, `/etc/sddm.conf.d/lucid-greeter.conf`, `/usr/share/sddm/themes/lucid/` | `lucid` theme synced per-user via `sync-sddm.sh` | **Essential (Active)** |
| **uwsm** | Universal Wayland Session Manager | `0.28.0-1` | pacman | `/usr/share/wayland-sessions/hyprland-uwsm.desktop` | — | **Essential (Active)** |
| **awww (`awww-daemon`)** | Animated Wayland wallpaper daemon | `0.12.1-1` | pacman | `~/.config/lucid/wallpaper-{outputs,transition}.conf` | Fade transition 1.0s @ 60fps | **Essential (Active)** |
| **Matugen** | Material You color generator & template engine | `4.2.0-1` | pacman | `~/.config/matugen/config.toml`, `~/.config/matugen/templates/` | Drives Quickshell, Hyprland, Kitty, GTK3/4, Qt6, KDE, Starship | **Essential (Active)** |
| **cliphist + wl-clipboard** | Wayland clipboard history daemon & tools | `0.7.0-2` / `2.3.0-1` | pacman | Spawned by Quickshell (`wl-paste --watch cliphist store`) | Integrated into Lucid Launcher (`Super+V`) | **Essential (Active)** |
| **grim + slurp + hyprpicker + tesseract** | Screenshot capture, region selection, color picker, OCR | `1.5.0` / `1.5.0` / `0.4.8` / `5.5.6` | pacman | Controlled via LucidShot (`qs ipc call snap ...`) | Styled by Lucid Shell | **Essential (Active)** |
| **wf-recorder** | Wayland screen recorder | `0.6.0-3` | pacman | Configured via `prefs.json` (`record*` keys) | Triggered from Lucid Control Centre | **Optional (Configured)** |
| **Cava** | Audio spectrum visualizer backend | `1.0.0-2` | pacman | `~/.config/cava/quickshell.conf`, `~/.cache/quickshell/lucid-cava.conf` | Feeds Lucid desktop visualiser widgets (`w9`, `w10`) | **Essential (Active)** |
| **KDE Connect** | Phone/desktop sync daemon | `26.12.0-1` | pacman | `~/.config/kdeconnect/`, `/etc/xdg/autostart/org.kde.kdeconnect.daemon.desktop` | Integrated with Lucid Shell (`kdeConnectEnabled: true`) | **Essential (Active)** |
| **nm-applet** | NetworkManager tray applet | `1.36.0-2` | pacman | `/etc/xdg/autostart/nm-applet.desktop` | GTK3 (`adw-gtk3-dark`) | **Essential (Active)** |
| **waybar** | Wayland status bar | `0.16.0-3` | pacman | None active (commented out in `modules/autostart.lua`) | — | **Installed (Inactive)** |
| **dunst** | Notification daemon | `1.13.2-3` | pacman | Masked via `~/.config/systemd/user/dunst.service -> /dev/null` | — | **Installed (Inactive)** |
| **wofi** | Wayland application launcher | `1.5.3-1` | pacman | Referenced only by inactive `~/.config/hypr/win11/config.lua` | — | **Installed (Inactive)** |
| **hyprpaper** | Wallpaper daemon | `0.8.5-6` | pacman | None active (superseded by `awww-daemon`) | — | **Installed (Inactive)** |
| **hypridle** | Wayland idle daemon | `0.1.8-2` | pacman | Managed by Lucid (`idleEnabled: false` in `prefs.json`) | — | **Installed (Inactive)** |
| **hyprsunset** | Wayland color temperature / night light | `0.4.0-3` | pacman | Managed by Lucid (`nightLight: false` in `prefs.json`) | — | **Installed (Inactive)** |
| **hyprpolkitagent / polkit-kde-agent** | Polkit auth agents | `0.2.0-5` / `6.8.4-1` | pacman | Lucid provides `lucidpolkit`; `polkit-kde-agent` in `/etc/xdg/autostart` | — | **Installed (Inactive)** |
| **python-pywal (`wal`)** | Alternative wallpaper color extractor | `3.3.0-11` | AUR (`yay`) | `~/.config/wal/` | Supported by Lucid (`set-wallpaper.sh`), currently inactive | **Optional (Inactive)** |

---

## 3. Terminals, Shells & Multiplexers

| Application | Purpose | Version | Source | Config Location | Theme / Visuals | Status |
| --- | --- | --- | --- | --- | --- | --- |
| **WezTerm** | Primary GPU-accelerated terminal emulator (independent of Kitty) | `20260716-195552-76b606ec` | pacman | `~/.config/wezterm/{wezterm.lua,lucid-colors.conf,lucid-glass.conf}` | Own Lucid palette & opacity (`0.40`); `JetBrains Mono` + system `JetBrainsMono Nerd Font Mono` `10pt`, `25px` padding | **Essential (Active)** |
| **Kitty** | Legacy secondary terminal emulator (no longer referenced by WezTerm, Dock, or Lucid specials) | `0.51.1-1` | pacman | `~/.config/kitty/` (legacy) | Pending `sudo pacman -R kitty kitty-terminfo kitty-shell-integration` | **Pending Removal** |
| **Konsole** | KDE terminal emulator | `26.12.0-1` | pacman | None customized | Qt6/KDE theme | **Installed (Inactive)** |
| **GNU Bash** | Default login & interactive shell | `5.3.20(1)` | pacman (`base`) | `~/.bashrc`, `~/.bash_profile`, `~/.bash_logout`, `/etc/inputrc` | Starship prompt | **Essential (Active)** |
| **Fish** | Friendly interactive shell | `4.10.0-1` | pacman | `~/.config/fish/config.fish` | Starship prompt, no greeting; launched by Kitty | **Optional (Configured)** |
| **Starship** | Cross-shell customizable prompt | `1.28.1-1` | pacman | `~/.config/starship.toml` | `[palettes.colors]` dynamically synced by `~/.config/lucid/sync-starship.sh` | **Essential (Active)** |
| **tmux** | Legacy terminal multiplexer (`~/.tmux.conf` removed, backed up) | `3.8a` | pacman | Removed (backup in `backups/2026-12-28/home/.tmux.conf`) | — | **Pending Removal (`sudo pacman -R tmux`)** |
| **Herdr** | Multi-agent / workspace terminal multiplexer | `0.9.5` | Local binary (`~/.local/bin/herdr`) | `~/.config/herdr/config.toml`, `themes/Cyberpunk-Neon.toml` | Custom `Cyberpunk-Neon` transparent theme (`#C6FF36` / `#8DFF00` accents), `Ctrl+Space` prefix | **Essential (Active)** |

---

## 4. Editors, Development & CLI Utilities

| Application | Purpose | Version | Source | Config Location | Theme / Visuals | Status |
| --- | --- | --- | --- | --- | --- | --- |
| **Neovim** | Primary modal text/code editor | `0.13.0-1` | pacman | `~/.config/nvim/init.lua`, `lazy-lock.json` | `oxocarbon.nvim` base + custom Cyberpunk-Neon highlight overrides + full transparency + custom Lualine | **Essential (Active)** |
| **Vim** | Classic modal editor | `9.2.1611-1` | pacman | None customized | Default | **Optional (Inactive)** |
| **Nano** | Simple CLI editor | `9.4-1` | pacman | None customized | Default | **Optional (Inactive)** |
| **Git** | Distributed VCS | `2.98.0-1` | pacman | `~/.gitconfig` (uses `gh auth git-credential`) | — | **Essential (Active)** |
| **GitHub CLI (`gh`)** | GitHub CLI & Git credential helper | `2.108.0-1` | pacman | `~/.config/gh/` (excluded — auth tokens) | — | **Essential (Active)** |
| **yay** | AUR helper | `13.1.1-1` | AUR | `~/.config/yay/` | — | **Essential (Active)** |
| **fzf / fd / ripgrep / zoxide / bat / jq** | Modern CLI search, navigation & JSON tools | `0.77.0` / `10.5.2` / `16.0.0` / `0.11.0` / `0.27.0` / `1.8.2` | pacman | Invoked by Neovim (`NvimTree` `z`/`Z`, `Snacks.picker.grep` uses `rg`) and Lucid scripts (`jq`) | — | **Essential (Active)** |
| **Fastfetch** | System info display | `2.73.1-1` | pacman | `~/.config/fastfetch/config.jsonc` | References missing `~/.local/share/fastfetch/images/hypr.png` (falls back to ASCII) | **Optional (Configured)** |
| **htop** | Interactive process viewer | `3.5.3-1` | pacman | `~/.config/htop/` (empty dir) | Terminal palette; bound to `Ctrl+Shift+Esc` (`special:sysmon`) | **Essential (Active)** |
| **Antigravity CLI (`agy`)** | AI coding assistant CLI | Installed in `~/.local/bin/agy` | Local installer | `~/.config/antigravity/`, `~/.gemini/` (excluded) | — | **Essential (Active)** |

---

## 5. File Managers, Browser & Desktop Applications

| Application | Purpose | Version | Source | Config Location | Theme / Visuals | Status |
| --- | --- | --- | --- | --- | --- | --- |
| **Lucid Lumen** | Built-in Lucid component (kept installed; no longer default file manager or FileChooser portal) | Lucid `1.21.2` | `~/.config/quickshell/lucidlumen/lumen` | Portal descriptor `~/.local/share/xdg-desktop-portal/portals/lucid.portal` removed (backed up) | Native Lucid Shell theme (`high-contrast-wb`) | **Installed (Inactive as FM)** |
| **KDE Dolphin** | Sole GUI file manager (`Super+E`, `inode/directory` default, Dock pin) | `26.12.0-1` | pacman | `~/.config/dolphinrc`, `~/.local/share/dolphin/shortcuts/Windows Explorer` | Qt6 Fusion + `Lucid.colors`, Glass opacity `0.88`, custom Windows Explorer keymap | **Essential (Active)** |
| **Yazi** | Blazing-fast terminal file manager | `26.9.1-2` | pacman | Default (integrated via `yazi.nvim` `<Space>y`/`<Space>Y`/`<C-Up>` and Herdr `prefix+y`) | Terminal palette + `chafa` previews | **Essential (Active)** |
| **Lucid Lens** | Default image & media viewer/editor (`image/*` MIME default) | Lucid `1.21.2` | `~/.config/quickshell/lucidlens/lens` | `~/.local/share/applications/lucid.lens.desktop`, `mimeapps.list` | Native Lucid Shell theme | **Essential (Active)** |
| **Lucid Clock / Print** | Built-in Lucid alarm/timer/pomodoro and printer apps | Lucid `1.21.2` | `~/.config/quickshell/lucid{clock,print}/` | Floating Hyprland window rules in `modules/windowrules.lua` | Native Lucid Shell theme | **Optional (Active)** |
| **Mozilla Firefox** | Primary web browser (Wayland native) | `162.0.2-1` | pacman | `~/.config/mozilla/firefox/` (profile data excluded) | GTK3 theme + Hyprland Glass opacity `0.88` | **Essential (Active)** |
| **GNOME Calculator** | Desktop calculator | `51.1-1` | pacman | Floating window rule (`200x400`, centered) + Glass `0.88`; `F12` bind disabled | GTK4 `adw-gtk3-dark` + Lucid colors | **Optional (Configured)** |

---

## 6. VM-Specific Guest Integration

| Application | Purpose | Version | Source | Config / Location | Status |
| --- | --- | --- | --- | --- | --- |
| **spice-vdagent / spice-vdagentd** | SPICE guest agent (host/guest clipboard & display resize) | `0.23.0-1` | pacman | System service + user service (`spice-vdagent.service`) | **VM (Active)** |
| **spice-wl-sync** | Custom Python script polling `xclip` <-> `wl-paste`/`wl-copy` every `0.4s` | Custom | `~/.local/bin/spice-wl-sync` | Copied to `config/applications/scripts/spice-wl-sync` | **VM (Installed; not running in `ps` during audit)** |

---

## 7. Neovim Plugin Inventory (`~/.config/nvim/lazy-lock.json`)

| Plugin | Status | Purpose |
| --- | --- | --- |
| `folke/lazy.nvim` | Active | Plugin manager |
| `nvimdev/dashboard-nvim` | Active | Hyper start screen with week header |
| `folke/snacks.nvim` | Active | Picker enabled (`files`, `grep`, `buffers`, `help`); explorer disabled |
| `nvim-tree/nvim-tree.lua` | Active | Left sidebar file explorer (width `32`, git icons, heavily customized keymap) |
| `nvim-tree/nvim-web-devicons` | Active | Filetype icons |
| `mikavilpas/yazi.nvim` | Active | Yazi file manager integration |
| `nyoom-engineering/oxocarbon.nvim` | Active | Base colorscheme overridden with custom Cyberpunk-Neon highlights & transparency |
| `MeanderingProgrammer/render-markdown.nvim` | Active | In-buffer Markdown headings, checkboxes, links, bullets rendering |
| `nvim-lualine/lualine.nvim` | Active | Statusline with custom Cyberpunk-Neon palette |
| `nvim-lua/plenary.nvim` | Active | Shared Lua dependency |
| `nvim-neo-tree/neo-tree.nvim` | **Disabled** (`enabled = false`) | Superseded by `nvim-tree.lua` |
| `Isrothy/neominimap.nvim` | **Disabled** (`enabled = false`) | Minimap plugin (kept in config, disabled) |
