# Typography & Font Rendering Audit

All values below are verified directly from configuration files, `gsettings`, `fc-list`, and `fc-match`.

---

## 1. Configured Fonts by Component

| Component | Configured Family | Size | Weight / Scale | Config Source | Actual Resolved Font (`fc-match` / Runtime) |
| --- | --- | --- | --- | --- | --- |
| **Lucid Shell (UI)** | `Google Sans` (pref) -> `Google Sans Flex` (loaded from `~/.local/share/fonts/lucid/GoogleSansFlex.ttf`) | Scaled by `fontScale = pf.fontScale (0.95) * typeBaseline (0.9) * uiScale (0.9) = 0.7695` | Variable font (`GoogleSansFlex.ttf`) | `prefs.json`, `Theme.qml`, SDDM `user-theme.conf` | `Google Sans Flex` in Quickshell/SDDM (note: raw `fc-match "Google Sans"` falls back to `Noto Sans`) |
| **GTK 2 / 3 / 4 Interface** | `Adwaita Sans` | `10 pt` | Regular (`400`) | `~/.gtkrc-2.0`, `gtk-3.0/settings.ini`, `gtk-4.0/settings.ini`, `gsettings` | `AdwaitaSans-Regular.ttf` (`Adwaita Sans`) |
| **GNOME Document Font** | `Adwaita Sans` | `12 pt` | Regular | `gsettings` (`document-font-name`), `prefs.json` | `AdwaitaSans-Regular.ttf` |
| **System Monospace (GTK/GNOME)** | `Adwaita Mono` | `11 pt` | Regular | `gsettings` (`monospace-font-name`), `prefs.json` | `AdwaitaMono-Regular.ttf` |
| **Qt6 Interface (`qt6ct`)** | `Adwaita Sans` | `10 pt` | Weight `400` | `~/.config/qt6ct/qt6ct.conf` | `AdwaitaSans-Regular.ttf` |
| **Qt6 Fixed (`qt6ct`)** | `Adwaita Mono` | `11 pt` | Weight `400` | `~/.config/qt6ct/qt6ct.conf` | `AdwaitaMono-Regular.ttf` |
| **WezTerm (Active Terminal)** | Fallback chain: `JetBrains Mono`, `JetBrainsMono Nerd Font Mono`, `Noto Color Emoji`, `Adwaita Mono`, `Noto Sans Mono` | `10.0 pt` | Regular / Bold (active tab) | `~/.config/wezterm/wezterm.lua` (independent of Kitty) | `JetBrainsMono-Regular.ttf` + system `JetBrainsMonoNerdFontMono-Regular.ttf` + `NotoColorEmoji.ttf` |
| **Kitty (Secondary Terminal)** | `JetBrainsMono Nerd Font Mono` | `10.0 pt` | Regular | `~/.config/kitty/kitty.conf` | `JetBrainsMonoNerdFontMono-Regular.ttf` |
| **Custom Python Popups (`win-menu.py`, `snap-layouts.py`)** | Inherited GTK3 (`Adwaita Sans`) | `15px` title (`700`), `13px` menu item, `12px` snap item, `11px` hint/section (`700`) | Regular `400` & Bold `700` | Inline GTK3 CSS in `user-scripts/*.py` | `Adwaita Sans` |
| **Starship & Neovim Icon Glyphs** | Powerline / Nerd Font glyphs (``, ``, `󰉋`, `󰘬`, ``, ``, `󰄱`, `󰱒`) | Inherits terminal (`10.0 pt`) | Regular / Bold | `starship.toml`, `nvim/init.lua` | Rendered via `Symbols Nerd Font Mono` (WezTerm) / `JetBrainsMono Nerd Font Mono` (Kitty) |

---

## 2. Font Rendering & Antialiasing Settings

Verified from `gsettings list-recursively org.gnome.desktop.interface` and `/etc/fonts/conf.d/`:
- **Antialiasing:** `grayscale` (`font-antialiasing = 'grayscale'`)
- **Hinting:** `slight` (`font-hinting = 'slight'`)
- **Font Rendering:** `automatic` (`font-rendering = 'automatic'`)
- **Subpixel RGBA Order:** `rgb` (`font-rgba-order = 'rgb'`)
- **Text Scaling Factor:** `1.0` (`text-scaling-factor = 1.0`, `scaling-factor = 0`)
- **User Fontconfig (`~/.config/fontconfig`):** Not present; uses standard Arch `/etc/fonts/conf.d/` defaults (`sans-serif -> Noto Sans`, `serif -> Noto Serif`, `monospace -> Noto Sans Mono`).

---

## 3. Installed Font Packages & Local Font Files

### Pacman Font Packages
- `ttf-jetbrains-mono-nerd 3.5.1-2` (JetBrains Mono + Nerd Font Regular/Mono/Propo/NL variants)
- `noto-fonts 1:2026.12.01-1`
- `noto-fonts-cjk 20240730-1`
- `noto-fonts-emoji 1:20260924-1`
- `ttf-dejavu 2.37+18+g9b5d1b2f-8`
- `ttf-liberation 2.1.5-2`
- `adwaita-fonts` (installed as dependency, provides `Adwaita Sans` & `Adwaita Mono`)

### Local / Bundled Fonts
- `~/.local/share/fonts/lucid/GoogleSansFlex.ttf` (`569,472` bytes, OFL license; also mirrored to `/usr/share/sddm/themes/lucid/fonts/GoogleSansFlex.ttf`) — **copied losslessly to `visual/assets/fonts/`**.
- `/usr/lib/kitty/fonts/` (shipped by `kitty 0.51.1-1`, added to WezTerm `font_dirs` for `Symbols Nerd Font Mono`).
