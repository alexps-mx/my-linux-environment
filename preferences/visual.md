# Visual Preferences & Aesthetic Identity

High-level summary of the visual design system observed across the environment. For exact values (HEX/RGBA codes, pixel dimensions, font metrics, shader/blur parameters, and asset inventory), refer to the dedicated files under [`../visual/`](../visual/).

---

## 1. Dual Aesthetic Architecture

The environment intentionally combines **two coordinated dark aesthetics**:

1. **Desktop, Shell & GUI Applications — Pure Monochrome High-Contrast Glass (`high-contrast-wb`, Dark Mode)**:
   - Pure `#000000` surfaces, pure `#ffffff` primary accent/text/active borders, `#d9d9d9` secondary text, `#111111`–`#262626` elevated container steps, and `#3d3d3d`/`#808080` outlines.
   - Frosted translucent glass surfaces: Lucid Shell `blurAmount = 0.5` + Hyprland compositor blur (`size = 9`, `passes = 3`), WezTerm/Kitty opacity `0.40`, Firefox/Dolphin/Calculator Glass opacity `0.88`, VSCodium `0.90`.
   - Generously rounded modern geometry: window corner radius `16 px` (`rounding_power = 3` squircle), pill-shaped floating island top bar, auto-hiding notched bottom dock, rounded desktop widgets.
   - Clean sans-serif UI typography (`Google Sans Flex` in Lucid Shell/SDDM, `Adwaita Sans` in GTK/Qt apps) paired with `JetBrains Mono` in terminals.

2. **Code & Multiplexer TUIs (`Neovim` & `Herdr`) — Transparent Cyberpunk-Neon**:
   - **Neovim** uses `oxocarbon.nvim` overridden with vivid neon syntax/UI accents (`#00F0FF` cyan, `#00FF9F` neon green, `#FF00A0` magenta, `#8F00FF` electric violet, `#FCEE09` yellow, `#FFB800` amber) over a **fully transparent background** (`bg = "none"`), letting WezTerm's `0.40` glass + Hyprland blur shine through.
   - **Herdr** uses a custom `Cyberpunk-Neon` theme (`#C6FF36` lime accent, `#8DFF00` neon green, `#E5EBDD` off-white text, `#171D16` active row, `#303A29` borders) with transparent panel/sidebar backgrounds (`"reset"`).

---

## 2. Shell Layout Preferences (`prefs.json`)

- **Top Bar:** Enabled, `island` pill style, `35 px` height, `17 px` top margin, `28 px` side margin, always visible (`barAutoHide: false`).
  - **Left:** Workspaces (`dots`, 6 workspaces), Media (`disc` pill), System Tray (`icons`).
  - **Center:** Inline Clock (`12h` format, short date, weather `6°`, no seconds).
  - **Right:** Notifications (`dot`), System pill (`wifi, bluetooth, volume, level, mic, battery` + keyboard layout `US`).
- **Bottom Dock:** Enabled, `notch` style, auto-hide + dynamic hide, `41 px` icons, pinned Firefox / Lumen / Kitty + running indicators.
- **Desktop Widgets:** Enabled (4 active widgets: `progress` top-left, `system` top-right, and 2 bottom full-width audio `visualiser` widgets). Desktop file icons are **disabled** (`desktopIcons: false`).
- **Shadows & Motion:** Window drop shadows are **disabled** (`shadow.enabled = false`) for a crisp flat-glass look; expressive animations & Lucid "jelly motion" (`jellyAmount = 1`) and cursor tilt physics (`tilt.limit = 4500`) are **enabled**.
- **Color Theme Family:** User authored 4 matching custom pure-black high-contrast themes in `~/.config/lucid/themes/`: `high-contrast-wb` (**active**), `high-contrast-blue` (`#00a6ff`), `high-contrast-green` (`#00e676`), and `high-contrast-red` (`#ff3333`), all sharing the curated wallpaper library in `~/Pictures/wallpapers/high-contrast-blue/`.
