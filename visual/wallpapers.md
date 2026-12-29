# Wallpapers & Live Backgrounds Audit

---

## 1. Wallpaper Engine & Transitions

- **Active Daemon:** `awww-daemon` (`awww 0.12.1-1`), autostarted by `~/.config/hypr/modules/autostart.lua`.
- **Setter Script:** `~/.config/hypr/scripts/wallpaper/set-wallpaper.sh` (copied to `config/hyprland/scripts/wallpaper/set-wallpaper.sh`).
- **Transition Config (`~/.config/lucid/wallpaper-transition.conf` & `prefs.json`):**
  - `TYPE = fade`
  - `DURATION = 1` second (`60 fps`)
  - `BEZIER = .54,0,.34,.99`
  - `ANGLE = 45`, `ORIGIN = center`, `WAVE = 20,20` (for non-fade presets)
- **Per-Output Rules (`~/.config/lucid/wallpaper-outputs.conf`):** Default (no per-output overrides).
- **Live Video Wallpapers (`prefs.json`):** `liveWallpapers = true`, `liveDecoder = auto`, `livePauseUnder = fullscreen`, `liveGameMode = pause`. Currently **no video wallpaper is active** (`~/.cache/current_live_wallpaper` line 1 is empty).
- **Custom Theme Shared Folder Patch (`Prefs.qml.patch`):** `high-contrast-wb`, `high-contrast-green`, and `high-contrast-red` all declare `"wallpaperDir": "high-contrast-blue"` in `meta.json`, so all four high-contrast themes share `~/Pictures/wallpapers/high-contrast-blue/`.

---

## 2. Active Wallpapers Observed During Audit

Because the user was browsing the Lucid wallpaper picker during the read-only audit, three wallpapers from `~/Pictures/wallpapers/high-contrast-blue/` were observed across the audit window (all under static theme `high-contrast-wb` dark):

| Observation Timestamp | Original Path | Format | Resolution | File Size | Preserved in Repo? |
| --- | --- | --- | --- | --- | --- |
| `18:40` (initial audit snapshot) | `~/Pictures/wallpapers/high-contrast-blue/pixel005.png` | PNG (8-bit sRGB RGBA) | `3200 × 1656` | `60,656 B` | **Yes** (lossless) -> [`assets/wallpapers/pixel005.png`](assets/wallpapers/pixel005.png) |
| `18:43` (visible in `desktop-full.png`) | `~/Pictures/wallpapers/high-contrast-blue/see001.jpg` | JPEG | `5184 × 2916` | `4.29 MB` | Catalogued only (shown in screenshot) |
| `18:44` (updated active wallpaper) | `~/Pictures/wallpapers/high-contrast-blue/shadow001.png` | PNG | `1920 × 1080` | `27,076 B` | **Yes** (lossless) -> [`assets/wallpapers/shadow001.png`](assets/wallpapers/shadow001.png) |
| SDDM Synced Background | `/usr/share/sddm/themes/lucid/users/alexps-mx/background.jpg` | JPEG | Synced copy from active wallpaper | `468 KB` | **Yes** -> [`assets/wallpapers/sddm-background.jpg`](assets/wallpapers/sddm-background.jpg) |

*(Note: `~/.config/hypr/colors.conf` also records `image = "/home/alexps-mx/Pictures/wallpapers/high-contrast-blue/japan001.png"` from the last time Matugen rendered `colors.conf`.)*

---

## 3. Complete Wallpaper Library Summary (`~/Pictures/wallpapers/`)

| Directory | File Count | Content Type | Notes |
| --- | ---: | --- | --- |
| `high-contrast-blue/` | **41** | 40 images (PNG/JPEG) + 1 MP4 (`218065.mp4`, `31 MB`) | **User's curated custom wallpaper collection** (shared by all 4 `high-contrast-*` themes) |
| `matugen/` | 61 | Stock Lucid images + 13 MP4 live wallpapers | Shipped by Lucid |
| `pywal/` | 61 | Stock Lucid images + 13 MP4 live wallpapers | Shipped by Lucid |
| `catppuccin-mocha/` | 7 | Stock Lucid images | Shipped by Lucid |
| `gruvbox/` | 7 | Stock Lucid images | Shipped by Lucid |
| `tokyo-night/` | 7 | Stock Lucid images | Shipped by Lucid |
| `nightfox/` | 5 | Stock Lucid images | Shipped by Lucid |
| `nord/` | 5 | Stock Lucid images | Shipped by Lucid |
| `high-contrast-{wb,green,red}/` | 0 each | Empty (redirected to `high-contrast-blue/` via `meta.json`) | Custom user themes |

### Full Manifest of User's Curated `~/Pictures/wallpapers/high-contrast-blue/` (41 files)

| Filename | Format | Resolution | Size |
| --- | --- | --- | ---: |
| `218065.mp4` | MP4 video | Live wallpaper | `31 MB` |
| `arch001.png` | PNG | `1920×1080` | `314 KB` |
| `arch002.png` | PNG | `4838×2721` | `209 KB` |
| `arch003.png` | PNG | `4838×2721` | `216 KB` |
| `arch004.png` | PNG | `1920×1080` | `1.30 MB` |
| `arch005.png` | PNG | `2560×1440` | `12.92 MB` |
| `arch006.png` | PNG | `4838×2721` | `225 KB` |
| `arch007.jpg` | JPEG | `1354×825` | `573 KB` |
| `arch008.jpg` | JPEG | `1920×1080` | `1.54 MB` |
| `arch008.png` | PNG | `3840×2160` | `837 KB` |
| `beachcraft001.png` | PNG | `2887×1500` | `3.38 MB` |
| `cloud001.jpg` | JPEG | `3840×2160` | `1.77 MB` |
| `cloud002.jpg` | JPEG | `2048×1152` | `119 KB` |
| `cloud003.jpg` | JPEG | `1680×1050` | `315 KB` |
| `cloud004.jpg` | JPEG | `5568×3712` | `13.56 MB` |
| `cloud005.jpg` | JPEG | `2560×1600` | `316 KB` |
| `gradient001.png` | PNG | `3072×2048` | `10.52 MB` |
| `gradient002.png` | PNG | `1600×1200` | `327 KB` |
| `gradient003.jpg` | JPEG | `2560×1600` | `147 KB` |
| `gradient003.png` | PNG | `2560×1440` | `11.13 MB` |
| `gradient004.png` | PNG | `1920×1200` | `2.70 MB` |
| `japan001.png` | PNG | `4097×2160` | `1.50 MB` |
| `nature001.jpg` | JPEG | `1366×768` | `146 KB` |
| `nature002.jpg` | JPEG | `1920×1200` | `432 KB` |
| `nature003.jpg` | JPEG | `1280×853` | `82 KB` |
| `nature004.jpg` | JPEG | `1920×1080` | `457 KB` |
| `nature005.jpg` | JPEG | `1920×1080` | `479 KB` |
| `neon001.jpg` | JPEG | `1920×1080` | `148 KB` |
| `neon002.jpg` | JPEG | `3840×2160` | `8.46 MB` |
| `neon003.png` | PNG | `2560×1440` | `5.19 MB` |
| `neon004.png` | PNG | `2048×1152` | `2.94 MB` |
| `neon005.jpg` | JPEG | `1684×2052` | `1.51 MB` |
| `pixel002.png` | PNG | `2700×5400` | `159 KB` |
| `pixel003.png` | PNG | `3200×1656` | `71 KB` |
| `pixel004.png` | PNG | `3000×5000` | `194 KB` |
| `pixel005.png` | PNG | `3200×1656` | `61 KB` |
| `pixel006.jpg` | JPEG | `3000×2000` | `1.10 MB` |
| `pixel007.png` | PNG | `1919×1019` | `17 KB` |
| `see001.jpg` | JPEG | `5184×2916` | `4.29 MB` |
| `shadow001.png` | PNG | `1920×1080` | `27 KB` |
| `spacecraft001.jpg` | JPEG | `1920×1080` | `538 KB` |
