# Geometry, Dimensions & Layout Specification

Combines exact values from live `hyprctl` runtime queries, configuration files, and observations from [`reference-screenshots/desktop-full.png`](reference-screenshots/desktop-full.png).

---

## 1. Monitor & Work Area (`hyprctl monitors all`)

| Property | Value | Source |
| --- | --- | --- |
| **Output Name** | `Virtual-1` (ID `0`, Red Hat QEMU Monitor) | Live `hyprctl` |
| **Resolution & Refresh** | `1280 × 800 @ 74.994 Hz` at `0,0` | Live `hyprctl` |
| **Physical Size** | `320 × 200 mm` (~101.6 DPI) | Live `hyprctl` |
| **Scale Factor** | `1.0` | Live `hyprctl` & `modules/monitors.lua` |
| **Transform** | `0` (normal landscape) | Live `hyprctl` |
| **Reserved Screen Area** | `left=0, top=47, right=0, bottom=0` px | Live `hyprctl` (claimed by Lucid top bar) |
| **Usable Work Area** | `1280 × 753 px` (`x=0, y=47`) | Derived (`800 - 47`) |
| **Single Tiled Window Geometry** | `1244 × 717 px` at `18, 65` | Live `hyprctl clients` (WezTerm & Firefox) |

---

## 2. Border Radius & Corner Rounding

| Component | Radius / Formula | Source |
| --- | --- | --- |
| **Hyprland Windows** | `rounding = 16 px`, `rounding_power = 3` (squircle; overrides base `25 px` / power `2`) | `lucid-settings.lua`, verified via `hyprctl getoption` |
| **Lucid Shell Global Scale** | `uiScale = 0.9`, `cornerScale = 0.75` (`prefs.json`); `rad(x) = round(x * uiScale * cornerScale)` | `prefs.json`, `Theme.qml` |
| **Lucid M3 Shape Tokens (base dp -> scaled at `0.9 × 0.75`)** | `xs=8 (5px)`, `sm=12 (8px)`, `md=16 (11px)`, `lg=20 (14px)`, `xl=28 (19px)`, `xlInc=32 (22px)`, `xxl=48 (32px)`, `pill/full=999` | `Theme.qml` |
| **Top Bar Island Corners** | Full pill (`barStyle = "island"`, `barFullCorner = 40`) | `prefs.json` + screenshot observation |
| **Bottom Dock Corners** | `dockRadius = 28` (`dockStyle = "notch"`) | `prefs.json` |
| **`win-menu.py` Popup** | Card `12 px`, Item `8 px` | `user-scripts/win-menu.py` |
| **`snap-layouts.py` Popup** | Panel `16 px`, Item button `8 px` | `user-scripts/snap-layouts.py` |

---

## 3. Lucid Shell Layer Surfaces & Component Dimensions

### Live Wayland Layer Geometry (`hyprctl layers`)
- **Level 0 (Background):** `awww-daemon` (`1280×800`), `quickshell` (`1280×800`)
- **Level 1 (Bottom — Desktop Widgets):** `quickshell` (`1280×800`)
- **Level 2 (Top — Bar & Popups):** `quickshell` (`1280×800`, `1280×361`, `1280×800`)
- **Level 3 (Overlay — Dock trigger/surface):** `quickshell` (`432×58` centered at `x=424, y=742`)

### Top Bar (`prefs.json` + [`top-bar.png`](reference-screenshots/top-bar.png))
- **Position:** Top, `island` pill style, `barHeight = 35` (scaled by `uiScale=0.9`, `barContentScale=1.05`, total reserved strip `47 px`).
- **Active Visible Modules (confirmed in `top-bar.png`):**
  - **Left Zone:** Workspaces pill (6 dots, active workspace highlighted as rounded squircle badge) + Media pill (`Nothing playing` + circular play button) + Tray pill (screen/monitor icon).
  - **Center Zone:** Clock pill (`6:43 PM · Mon 28` + rain weather icon `6°`).
  - **Right Zone:** Notification bell pill (circular) + System pill (`US` keyboard layout, network icon, speaker `100`, mic icon).
- **Hidden Modules (`false` in `prefs.json`):** `showStart`, `showApps`, `showWindow`, `showPower`, `showPrivacy`.

### Bottom Dock (`prefs.json`)
- **Style:** `notch`, `dockAutoHide = true`, `dockDynamicHide = true`.
- **Icon Size:** `41 px` (`dockIconTiles = true`, `dockHoverEffect = 1.2`, `dockMagnify = false`).
- **Overlay Footprint (`hyprctl layers`):** `432 × 58 px` at `(424, 742)`.

### Desktop Widgets (`~/.config/quickshell/lucidwidgets/widgets.json`)

| UID | Type & Variant | Position `(wx, wy)` | Dimensions `(bw × bh)` | Options | Visible in `desktop-full.png` |
| --- | --- | --- | --- | --- | --- |
| `w3` | `progress` (`bars`) | `(30, 66)` | `300 × 204 px` | `span: day`, `tone: surface` (shows Today / This week / December / 2026 wavy bars) | Yes (top-left) |
| `w4` | `system` (`bars`) | `(990, 66)` | `300 × 170 px` | CPU, RAM, Disk bars, `interval: 2s`, `tone: auto` | Yes (top-right) |
| `w9` | `visualiser` (`bars`) | `(0, 656)` | `1280 × 131 px` | `density: wide`, `tint: accent`, `frost: true`, `rounded: true`, `idleFade: true` | Idle-faded (no audio playing) |
| `w10` | `visualiser` (`wave`) | `(0, 713)` | `1280 × 87 px` | `density: normal`, `tint: gradient`, `frost: false`, `rounded: true`, `idleFade: true` | Idle-faded (no audio playing) |

---

## 4. Window Rule & App Fixed Dimensions

| Application / Window | Rule / Behavior | Dimensions | Source |
| --- | --- | --- | --- |
| **Lucid Settings** (`org.quickshell`) | Floating, centered | `1180 × 800 px` | `modules/windowrules.lua` |
| **GNOME Calculator** (`org.gnome.Calculator`) | Floating, centered | `200 × 400 px` | `modules/windowrules.lua` |
| **Lucid Clock / Print / Lumen dialogs / File choosers** | Floating, centered | Native app size | `modules/windowrules.lua`, `modules/lumen.lua` |
| **`hyprland-run`** | Floating | Positioned at `x=20, y=monitor_h-120` | `modules/windowrules.lua` |
| **Toggle Float (`Super+Space`)** | Floating, centered | Resized to `1366 × 768 px` | `keybinds.json` |
| **`hypr-user.lua` Center Snap Presets** | `center_lg` / `center_md` | `80% × 82%` / `62% × 68%` of inner work area | `hypr-user.lua` |
| **`win-menu.py` (`Alt+Space`)** | Overlay anchored near active window top-left (`+12, +12`, clamped) | Item `min-width: 185 px` | `user-scripts/win-menu.py` |
| **Neovim `NvimTree` Sidebar** | Left split | Width `32` columns | `nvim/init.lua` |
| **Herdr Sidebar** | Left panel | Default `24` cols (min `18`, max `32`) | `herdr/config.toml` |
