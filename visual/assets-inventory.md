# Visual Assets & Reference Screenshots Inventory

All copied visual assets preserve original file formats and quality (no re-encoding or lossy conversion). Private photos and unrelated personal files were excluded.

---

## 1. Visual Assets Preserved in `visual/assets/`

| Repository Path | Original System Path | Type / Format | Resolution / Size | Status |
| --- | --- | --- | --- | --- |
| [`assets/wallpapers/pixel005.png`](assets/wallpapers/pixel005.png) | `~/Pictures/wallpapers/high-contrast-blue/pixel005.png` | PNG (8-bit sRGB RGBA) | `3200 × 1656` (`60 KB`) | Active at initial audit snapshot (`18:40`) |
| [`assets/wallpapers/shadow001.png`](assets/wallpapers/shadow001.png) | `~/Pictures/wallpapers/high-contrast-blue/shadow001.png` | PNG | `1920 × 1080` (`27 KB`) | Active at end of audit (`18:44`) |
| [`assets/wallpapers/sddm-background.jpg`](assets/wallpapers/sddm-background.jpg) | `/usr/share/sddm/themes/lucid/users/alexps-mx/background.jpg` | JPEG | `468 KB` | Active SDDM greeter background |
| [`assets/fonts/GoogleSansFlex.ttf`](assets/fonts/GoogleSansFlex.ttf) | `~/.local/share/fonts/lucid/GoogleSansFlex.ttf` | TrueType Variable Font (OFL) | `569 KB` | Active Lucid Shell & SDDM UI font |
| [`assets/fonts/OFL-GoogleSansFlex.txt`](assets/fonts/OFL-GoogleSansFlex.txt) | `~/.local/share/fonts/lucid/OFL-GoogleSansFlex.txt` | License text | `4.5 KB` | Font license |
| [`assets/icons/lumen.svg`](assets/icons/lumen.svg) | `~/.config/quickshell/lucidlumen/lumen.svg` | SVG vector icon | Vector | Active Lucid Lumen app icon |
| [`assets/icons/lens.svg`](assets/icons/lens.svg) | `~/.config/quickshell/lucidlens/lens.svg` | SVG vector icon | Vector | Active Lucid Lens app icon |
| [`assets/icons/clock.svg`](assets/icons/clock.svg) | `~/.config/quickshell/lucidclock/clock.svg` | SVG vector icon | Vector | Active Lucid Clock app icon |
| [`assets/icons/print.svg`](assets/icons/print.svg) | `~/.config/quickshell/lucidprint/print.svg` | SVG vector icon | Vector | Active Lucid Print app icon |
| [`assets/icons/settings.svg`](assets/icons/settings.svg) | `~/.config/quickshell/lucidprefs/settings.svg` | SVG vector icon | Vector | Active Lucid Settings app icon |

---

## 2. Reference Screenshots Preserved in `visual/reference-screenshots/`

Captured directly from the live Wayland compositor using already-installed `grim 1.5.0` (verified free of sensitive/personal information):

| Repository Path | Capture Method | Resolution | Size | Visual Elements Shown |
| --- | --- | --- | ---: | --- |
| [`reference-screenshots/desktop-full.png`](reference-screenshots/desktop-full.png) | Live `grim` capture | `1280 × 800` PNG | `1.1 MB` | Complete desktop (`high-contrast-wb` dark), floating island top bar, top-left Progress widget (`w3`), top-right System widget (`w4`), `lucid-cursors` pointer, `see001.jpg` wallpaper, and Lucid Launcher in Wallpaper Picker mode (bottom) |
| [`reference-screenshots/top-bar.png`](reference-screenshots/top-bar.png) | Lossless crop (`1280×65+0+0`) from `desktop-full.png` | `1280 × 65` PNG | `90 KB` | Detailed view of Lucid Shell floating island top bar: 6-workspace dots, media pill, tray pill, centered clock + weather (`6°`), notifications bell, and system pill (`US`, network, volume `100`, mic) |

### Screenshots Not Captured (Read-Only Limitation)
- Standalone views of **Terminal (WezTerm)**, **File Manager (Lumen / Dolphin)**, **Neovim**, and **Multi-Window Tiling Arrangement** were **not captured** because switching workspaces or launching/focusing apps would have disturbed the user's live desktop session during a strictly read-only audit.

---

## 3. Referenced External Visual Assets (Not Copied Into Git)

| Original Path | Type | Status | Reason Not Copied |
| --- | --- | --- | --- |
| `~/.local/share/icons/FairyWren_Dark/` | Full icon pack | Active | Large multi-thousand-SVG icon theme (installable upstream) |
| `~/.local/share/icons/FairyWren_Light/` | Full icon pack | Inactive | Large icon theme |
| `~/.local/share/icons/lucid-cursors/` | Hyprcursor + Xcursor pack | Active | Generated dynamically by Lucid (`lucidprefs/cursortheme.py`) from Nimbus/Bibata sources |
| `~/Pictures/wallpapers/high-contrast-blue/` (remaining 39 files) | Curated wallpapers + 1 MP4 | Available | Multi-megabyte binary media (~120 MB); full inventory recorded in [`wallpapers.md`](wallpapers.md) |
| `~/Pictures/wallpapers/{matugen,pywal,catppuccin-mocha,gruvbox,nightfox,nord,tokyo-night}/` | Stock Lucid wallpapers + 26 MP4s | Available | Shipped with upstream `Sn3akyy1/lucid` (~700+ MB) |
| `~/.local/share/fastfetch/images/hypr.png` | Fastfetch PNG logo | **MISSING** | Referenced by `~/.config/fastfetch/config.jsonc` but does not exist on disk |
