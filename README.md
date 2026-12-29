# my-linux-environment

Comprehensive, read-only audit snapshot and source-of-truth documentation for reproducing a personal **Arch Linux + Hyprland + Lucid Shell** desktop environment.

> **Current Phase:** Applied Configuration Snapshot (2026-12-28). Approved user-level changes have been applied to both the live system and this repository with pre-change backups in [`backups/2026-12-28/`](backups/2026-12-28/). Package removals (`kitty`, `tmux`) require interactive `sudo` approval by the user. See [`AGENTS.md`](AGENTS.md) for current rules and status.

## Environment Summary

| Component | Active Configuration | Source / Version |
| --- | --- | --- |
| **Operating System** | Arch Linux (`x86_64`, rolling) | Kernel `7.3.11-arch1-2` (KVM/QEMU VM host) |
| **Session & Login** | SDDM (`lucid` theme) -> `uwsm` -> `start-hyprland` | `sddm 0.21.0-7`, `uwsm 0.28.0-1` |
| **Compositor / WM** | Hyprland (Lua configuration API) | `hyprland 0.57.2-5` + `dynamic-cursors` v0.1 plugin |
| **Desktop Shell** | Lucid Shell on Quickshell | Lucid `v1.21.2` (`Sn3akyy1/lucid@5ce4e7d`), `quickshell 0.3.2-1` |
| **Active Theme** | `high-contrast-wb` (dark mode, custom user theme) | Monochrome black/white Material 3 palette via Lucid/Matugen |
| **Default Terminal** | WezTerm (`TERMINAL=wezterm`, independent of Kitty) | `wezterm 20260716-195552-76b606ec` (own `lucid-colors.conf` + `lucid-glass.conf`, `JetBrainsMono Nerd Font Mono`) |
| **Secondary Terminal** | Kitty (deprecated — pending `sudo pacman -R`) | `kitty 0.51.1-1` (no longer used by WezTerm, Dock, or Lucid specials) |
| **Login Shell & Prompt** | GNU Bash `5.3.20` + Starship `1.28.1` | Fish `4.10.0` also installed and configured with Starship |
| **Multiplexer** | `herdr 0.9.5` (`Ctrl+Space` prefix, Cyberpunk-Neon theme) | `herdr` (`~/.local/bin/herdr`); `tmux` config removed & package pending `sudo pacman -R` |
| **Editor** | Neovim `v0.13.0` (`lazy.nvim`, Oxocarbon + Cyberpunk custom highlights, NvimTree, Snacks + `ripgrep`, Yazi, render-markdown) | `neovim 0.13.0-1`, `ripgrep 16.0.0-1` (verified `rg=1`) |
| **File Manager** | KDE **Dolphin** (sole file manager: `Super+E`, `inode/directory`, Dock pin, Windows Explorer shortcuts) + **Yazi** (TUI) | `dolphin 26.12.0-1`, `yazi 26.9.1-2` (Lumen portal removed; Lumen binary kept inside Lucid) |
| **Browser** | Mozilla Firefox `162.0.2` (Wayland native, Glass opacity `0.88`) | `firefox 162.0.2-1` |
| **Wallpaper Daemon** | `awww-daemon` (`awww 0.12.1-1`) | Per-theme folders in `~/Pictures/wallpapers/` |
| **Audio** | PipeWire `1.6.12` + WirePlumber `0.5.21` + `pipewire-pulse` | Built-in Audio Analog Stereo (ICH9 HD Audio) |
| **Clipboard** | `wl-clipboard` + `cliphist` (managed by Quickshell) | `Super+V` opens Lucid clipboard history |
| **Screenshots / OCR / Picker** | LucidShot (`grim` + `slurp` + `tesseract` + `hyprpicker`) | `Print`, `Super+Print`, `Super+D`, `Super+Shift+T`, `Super+Shift+C` |

## Key Design Characteristics

1. **Hyprland Native Lua Configuration (`hyprland.lua`)**: Modular Lucid Lua configuration (`modules/*.lua`) layered with persistent user overrides (`hypr-user.lua`, `hypr-win-text.lua`) and GTK3 Layer-Shell Python helpers (`win-menu.py`, `snap-layouts.py`).
2. **Windows-Familiar Window & Text Ergonomics Without Breaking Terminal Workflows**:
   - `Super+Arrows` exact half-screen snapping and two-step maximize/fullscreen; `Alt+Space` Windows-style system menu (`R/M/S/N/X/C`) with interactive Move/Size submaps; `Super+Z` Snap Layouts & Hyprland layout switcher; `Alt+F4` close; `Ctrl+Alt+Delete` session screen; `Ctrl+Shift+Escape` system monitor.
   - `hypr-win-text.lua` bridges Windows `Ctrl+Y` (Redo) to Linux `Ctrl+Shift+Z` globally **only** in non-terminal, non-LibreOffice apps by dynamically disabling the compositor bind whenever a `+terminal`-tagged window or exclusive layer is focused.
   - Vim-style directional focus (`Super+H/J/K/L`) and swapping (`Super+Ctrl+H/J/K/L`), plus Vim-oriented bindings across `herdr` and `neovim`.
3. **Unified Monochrome High-Contrast Visual Pipeline**: Lucid's custom `high-contrast-wb` theme (`#000000` surfaces, `#ffffff` primary/ink, `#d9d9d9` secondary ink) propagates automatically via `matugen` / Lucid renderers to Quickshell, Hyprland borders, GTK 3/4, Qt6 (`qt6ct`), KDE (`Lucid.colors`), WezTerm (independent `~/.config/wezterm/lucid-colors.conf` via live file watch), Starship, and SDDM.
4. **Distinct Cyberpunk-Neon TUI Aesthetic**: Neovim and Herdr intentionally keep a custom high-contrast Cyberpunk-Neon palette on transparent backgrounds so WezTerm's Glass opacity (`0.40`) and Hyprland's blur (`size=9, passes=3`) show through.

## Repository Structure

```text
my-linux-environment/
├── README.md                     # Repository overview (this file)
├── AGENTS.md                     # Repository state, audit restrictions, and contributor rules
├── config/                       # Sanitized copies of active configuration files
│   ├── shortcuts/                # Central copies of keybinding definitions (Lucid, Win-Text, Dolphin)
│   ├── hyprland/                 # Active Hyprland Lua configs, modules, scripts, and user-scripts
│   ├── lucid-shell/              # Lucid Shell state JSONs, QML patches, custom themes, SDDM, Matugen
│   ├── neovim/                   # Neovim init.lua and lazy-lock.json
│   ├── terminal/                 # WezTerm (independent), Herdr configs, and xdg-terminals.list
│   ├── shell/                    # Bash, Fish, Starship, and /etc/inputrc reference
│   └── applications/             # Dolphin, GTK 2/3/4, Qt6ct, KDE, Fastfetch, Cava, XDG, icons, Git
├── backups/                      # Dated pre-change backups (`2026-12-28/` + `MANIFEST.md`)
├── preferences/                  # Human-readable workflow and design preference specifications
│   ├── keyboard.md               # Global keyboard philosophy, layout, and modifier roles
│   ├── text-navigation.md        # Text editing, clipboard, terminal vs GUI separation
│   ├── window-navigation.md      # Window management, snapping, submaps, workspaces, gestures
│   ├── applications.md           # Preferred applications, defaults, and role assignments
│   └── visual.md                 # High-level visual identity and aesthetic rules
├── visual/                       # Exact visual specification, assets, and screenshots
│   ├── colors.md                 # Exact HEX/RGB/RGBA palettes across every component
│   ├── typography.md             # Fonts, sizes, scaling formulas, fallbacks, rendering
│   ├── spacing.md                # Gaps, padding, margins, bar/dock/launcher spacing
│   ├── geometry.md               # Monitor, reserved areas, window/bar/dock/widget dimensions
│   ├── themes.md                 # GTK, Qt, KDE, Icon, Cursor, Lucid, Terminal, Neovim, SDDM themes
│   ├── effects.md                # Blur, shadows, opacity, Glass rules, animations, cursor physics
│   ├── wallpapers.md             # Wallpaper daemon, transitions, active & catalogued wallpapers
│   ├── assets-inventory.md       # Complete asset manifest with original paths and formats
│   ├── assets/                   # Lossless copies of active wallpapers, GoogleSansFlex font, SVGs
│   └── reference-screenshots/    # Captured live Wayland screenshots (`desktop-full.png`, `top-bar.png`)
├── packages/                     # Package inventories for future reproduction
│   ├── applications.txt          # Curated & categorized software inventory
│   ├── explicit-pacman.txt       # Raw `pacman -Qe` snapshot (126 packages)
│   ├── aur-packages.txt          # Raw `pacman -Qm` snapshot (3 packages)
│   └── all-packages-snapshot.txt # Raw `pacman -Q` snapshot (794 total packages)
└── audit/                        # Detailed technical audit reports
    ├── system.md                 # OS, kernel, hardware, boot, graphics, audio, network, session
    ├── applications.md           # Complete application audit (essential, optional, inactive, custom)
    ├── shortcuts.md              # Centralized cross-environment keyboard shortcut inventory & conflicts
    ├── services.md               # Systemd system & user units, autostart, background processes
    ├── dependencies.md           # Dependency graph, relationships, broken references, conflicts
    ├── configuration-map.md      # Authoritative mapping of repo paths <-> original system paths
    └── unresolved-items.md       # Inaccessible items, unknowns, and audit limitations
```

## Starting Points

- **Need exact shortcuts & conflict analysis?** Read [`audit/shortcuts.md`](audit/shortcuts.md) and [`preferences/keyboard.md`](preferences/keyboard.md).
- **Need to trace where every config file lives on disk?** Read [`audit/configuration-map.md`](audit/configuration-map.md).
- **Need exact visual tokens & screenshots?** Browse [`visual/colors.md`](visual/colors.md), [`visual/geometry.md`](visual/geometry.md), and [`visual/reference-screenshots/`](visual/reference-screenshots/).
- **Need to review unknowns, broken references, or inactive clutter?** Read [`audit/dependencies.md`](audit/dependencies.md) and [`audit/unresolved-items.md`](audit/unresolved-items.md).
