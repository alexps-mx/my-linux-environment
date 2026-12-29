# Dependencies, Component Relationships & Detected Issues

**Audit Date:** 2026-12-28

---

## 1. Component Dependency Architecture

```mermaid
flowchart TD
    SDDM["SDDM (lucid theme)"] --> UWSM["uwsm session"]
    UWSM --> Hyprland["Hyprland 0.57.2 (hyprland.lua)"]

    Hyprland --> Modules["modules/*.lua (Lucid shipped)"]
    Hyprland --> HyprUser["hypr-user.lua (Snapping / Submaps)"]
    HyprUser --> WinText["hypr-win-text.lua (Ctrl+Y Redo)"]
    Hyprland --> DynCursor["dynamic-cursors.so (v0.1 plugin)"]

    Modules --> Keybinds["~/.config/lucid/keybinds.json"]
    Keybinds --> QS["Lucid Shell (Quickshell 0.3.2)"]
    Keybinds --> WinMenu["user-scripts/win-menu.py (GTK3 + GtkLayerShell)"]
    Keybinds --> SnapLayouts["user-scripts/snap-layouts.py (GTK3 + GtkLayerShell)"]
    Keybinds --> XdgTerm["xdg-terminal-exec -> WezTerm"]
    Keybinds --> Dolphin["KDE Dolphin (sole file manager)"]

    Modules --> Awww["awww-daemon (Wallpapers)"]
    QS --> Cliphist["wl-paste + cliphist"]
    QS --> Cava["cava (Visualiser widgets)"]
    QS --> LucidShot["grim + slurp + tesseract + hyprpicker"]
    QS --> PipeWire["PipeWire + WirePlumber + pactl"]

    Matugen["Lucid Theme Engine + Matugen 4.2"] --> QSCache["~/.cache/quickshell/matugen.json"]
    QSCache --> QS
    QSCache --> HyprBorders["Hyprland borders & Python popups"]
    Matugen --> WezColors["~/.config/wezterm/lucid-colors.conf"]
    WezGlass["~/.config/wezterm/lucid-glass.conf"] --> WezTerm["WezTerm (independent, live file watch)"]
    WezColors --> WezTerm
    Matugen --> Toolkits["GTK 3/4 + Qt6ct + KDE Lucid.colors"]
    QS --> StarshipSync["sync-starship.sh -> starship.toml"]
    QS --> SddmSync["sync-sddm.sh -> /usr/share/sddm/themes/lucid/users/alexps-mx/"]

    WezTerm --> Bash["Bash + Starship"]
    WezTerm --> Herdr["herdr 0.9.5 (Cyberpunk-Neon)"]
    WezTerm --> Nvim["Neovim 0.13 (lazy.nvim + rg + fzf + zoxide + yazi)"]
```

---

## 2. Detailed Dependency Chains

### Hyprland -> Plugins, Modules & Scripts
- `~/.config/hypr/hyprland.lua` loads 19 `modules/*.lua` files in strict order, ending with `modules.settings` and finally `hypr-user.lua` (which requires `hypr-win-text.lua`).
- `modules/binds.lua` parses `~/.config/lucid/keybinds.json` using `modules/json.lua`, invokes `modules/specials.lua` for scratchpads, and writes load status to `$XDG_RUNTIME_DIR/lucid-keybinds-status.json`.
- `modules/decorations.lua` reads `~/.cache/quickshell/matugen.json` directly for `active_border` (`primary`) and `inactive_border` (`outline_variant`).
- `modules/autostart.lua` calls `~/.config/hypr/scripts/cursor-plugin.sh ensure`, which depends on `git`, `make`, `g++`, `pkg-config`, and Hyprland's C++ headers (`pacman` `hyprland` + `base-devel`) whenever Hyprland's ABI changes.
- `user-scripts/win-menu.py` and `user-scripts/snap-layouts.py` depend on `python3`, `python-gobject`, `gtk3`, `gtk-layer-shell`, `hyprctl`, `~/.cache/quickshell/matugen.json`, and the global Lua `UserWin` table exported by `hypr-user.lua`.

### Lucid Shell -> Quickshell, System Daemons & Local Patches
- Upstream repository cloned at `~/lucid` (`https://github.com/Sn3akyy1/lucid.git`, tag `1.21.2`, commit `5ce4e7d`), deployed to `~/.config/quickshell/`.
- Depends on `quickshell`, `qt6-wayland`, `qt6-5compat`, `qt6-svg`, `qt6-multimedia-ffmpeg`, `qt6-imageformats`, `awww`, `matugen`, `imagemagick`, `jq`, `inotify-tools`, `cliphist`, `wl-clipboard`, `grim`, `slurp`, `tesseract` (+ `tesseract-data-eng`), `hyprpicker`, `brightnessctl`, `cava`, `python-pillow`, `python-cairo`, `python-numpy`, `python-fonttools`, `python-dateutil`, `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk`.
- **Two local QML patches** exist in `~/.config/quickshell/` (saved in `config/lucid-shell/quickshell-patches/`):
  1. `Bt.qml`: Guards `refresh()`/`probePush()` on `root.present` and wraps `bluetoothctl` with `pgrep -x bluetoothd` + `timeout 3` so the shell does not stall on systems without Bluetooth.
  2. `Prefs.qml`: Extends `wallpaperDirFor(themeId)` to honor `"wallpaperDir"` inside custom user theme `meta.json` files (used by `high-contrast-wb`, `high-contrast-green`, and `high-contrast-red` to share `~/Pictures/wallpapers/high-contrast-blue/`).

### Terminal -> Independent Lucid Palette Bridge -> Shell & Fonts
- **WezTerm (`~/.config/wezterm/wezterm.lua`)** is now **completely independent of Kitty**:
  - Reads and live-watches `~/.config/wezterm/lucid-colors.conf` (written by Matugen `[templates.wezterm]` and `apply-theme.sh`) and `~/.config/wezterm/lucid-glass.conf` (`background_opacity 0.40`).
  - Uses system-installed `JetBrainsMono Nerd Font Mono` (`ttf-jetbrains-mono-nerd`) instead of `/usr/lib/kitty/fonts`.
  - No Kitty paths, fonts, or signals remain in WezTerm or active launcher paths (`Dock.qml`, `Specials.qml`, `lucid-specials.lua`, `modules/binds.lua`, `pinned.json`).

### File Manager & XDG Portal (Unified on Dolphin)
- `SUPER + E` -> `dolphin`
- Lucid Dock pin -> `org.kde.dolphin`
- `mimeapps.list` (`inode/directory`) -> `org.kde.dolphin.desktop`
- XDG FileChooser portal (`~/.config/xdg-desktop-portal/hyprland-portals.conf`) -> `kde;gtk;gnome` (`lucid.portal` removed so Lumen is never selected; currently falls back to `xdg-desktop-portal-gtk` because `xdg-desktop-portal-kde` is not installed and pulls in `plasma-workspace`).

---

## 3. Broken References, Missing Dependencies & Inconsistencies (Observed, Not Repaired)

| Category | Component / File | Finding |
| --- | --- | --- |
| **Broken File Reference** | `~/.config/fastfetch/config.jsonc` | `"logo.source": "~/.local/share/fastfetch/images/hypr.png"` does **not exist** on disk. Fastfetch falls back to ASCII logo. |
| **RESOLVED** | Neovim `snacks.nvim` (`<leader>fg`, NvimTree `S`) | `ripgrep 16.0.0-1` (`/usr/bin/rg`) IS installed (dependency of `ripgrep-all 0.10.10-3`). Verified `vim.fn.executable("rg") == 1` and `Snacks.picker.grep` available. *(Initial audit checked only `pacman -Qe`.)* |
| **RESOLVED** | WezTerm -> Kitty dependency | Removed all Kitty paths/fonts from `wezterm.lua`, `matugen/config.toml`, `apply-theme.sh`, `Dock.qml`, `Specials.qml`, `lucid-specials.lua`, `modules/binds.lua`, and `pinned.json`. |
| **RESOLVED** | File Manager Split (Lumen vs Dolphin) | Unified on **Dolphin** (`Super+E`, `inode/directory`, Dock pin, `lucid.portal` removed). Note: `xdg-desktop-portal-kde` is not installed (depends on `plasma-workspace`), so portal currently falls back to `gtk`. |
| **PENDING (`sudo`)** | Package removal (`kitty`, `tmux`) | Configs cleaned & backed up; user must run `sudo pacman -R kitty kitty-terminfo kitty-shell-integration tmux`. |
| **NEW CONFLICT** | WezTerm `Super+V` vs Hyprland `SUPER+V` | WezTerm paste was changed from `Ctrl+V` to `Super+V` as requested. Hyprland global `SUPER+V` (Clipboard history) was NOT modified per instructions and will intercept `Super+V` until user decides. |
| **Missing Optional CLI Tool** | Hyprland `keybinds.json` (`exit`, `SUPER + M`) | Command checks `command -v hyprshutdown` (not installed) and falls back to `hyprctl dispatch 'hl.dsp.exit()'`. (Note: `hyprctl dispatch` syntax for Lua exit vs `hyprctl dispatch exit` was not tested due to read-only rule.) |
| **Missing Diagnostic Tools** | System graphics verification | `glxinfo` (`mesa-utils`) and `vulkaninfo` (`vulkan-tools`) are not installed. |
| **Font Resolution Mismatch** | Lucid `prefs.json` vs Fontconfig | `prefs.json` stores `"fontFamily": "Google Sans"`; `fc-match "Google Sans"` resolves to `Noto Sans`, while Lucid actually loads `~/.local/share/fonts/lucid/GoogleSansFlex.ttf` (`Google Sans Flex`, confirmed in SDDM `theme.conf`). Similarly `fc-match "Symbols Nerd Font Mono"` resolves to `Noto Sans Mono` globally, while WezTerm locates it via `config.font_dirs = { "/usr/lib/kitty/fonts" }`. |
| **Implicit Cross-Terminal Dependency** | WezTerm -> Kitty | WezTerm relies on `/usr/lib/kitty/fonts` and `~/.config/kitty/{matugen-colors,lucid-glass}.conf`. Removing Kitty without adjusting WezTerm/Matugen would break WezTerm's font dir and Lucid color sync. |
| **Terminal / Shell Inconsistency** | WezTerm vs Kitty / Bash vs Fish | Default terminal is WezTerm (`TERMINAL=wezterm`, `xdg-terminals.list`, `kdeglobals`), launching `bash`. However, Lucid's Dock pins `kitty` (`luciddocks/pinned.json`), `lucid-specials.lua` launches `htop` in `kitty`, and `kitty.conf` launches `fish`. |
| **File Manager Split** | Lumen vs Dolphin | `Super+E` and XDG FileChooser portal use **Lumen**, while `mimeapps.list` sets `inode/directory=org.kde.dolphin.desktop`. |
| **Duplicate / Inactive Configs** | `~/.config/hypr/win11/` | Full custom Win11-Hypr implementation (Lua + Python + compiled C binary `win11-ui`) sits in `~/.config/hypr/win11/`, completely **unloaded** in `hyprland.lua`. |
| **Stray Directory Inside Hyprland Config** | `~/.config/hypr/yay/` | Full Git clone and makepkg build directory for `yay` left inside `~/.config/hypr/yay/`. |
| **Backup Clutter** | `~/.config/hypr/backups/`, `~/.config/hypr.backup-*`, `~/.config/dolphin-backup-*`, `~/.bashrc.backup-*`, `~/.config/fish/config.fish.backup-*`, `~/.config/herdr/config.toml.backup-*` | Timestamped backups from setup iterations remain on disk. |
| **Superseded Installed Packages** | `waybar`, `dunst`, `wofi`, `hyprpaper`, `konsole`, `hyprpolkitagent`, `polkit-kde-agent`, `hypridle`, `hyprsunset` | Installed via `pacman` but inactive or superseded by Lucid Shell (`dunst.service` is explicitly masked). |
| **Hardware-Specific Unused Drivers** | `vulkan-{intel,radeon,nouveau}`, `xf86-video-*`, `intel-media-driver`, `bluez*` | Installed on VM image; unused under current KVM Virtio-GPU / no-Bluetooth hardware. |
| **Shortcut Conflicts** | Global Hyprland vs Applications | See full conflict matrix in [`audit/shortcuts.md`](shortcuts.md#12-conflict--interaction-analysis) (especially bare `F1`–`F6`/`F8`/`F11` global binds, WezTerm `Ctrl+V`, and shared `Ctrl+Space` prefix in `tmux` + `herdr`). |
