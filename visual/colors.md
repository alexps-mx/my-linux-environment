# Color Specification

**Active Desktop Theme:** `high-contrast-wb` (`dark` mode) — verified in `~/.cache/current_theme` and `~/.cache/current_mode`.  
**Source Accuracy:** All values below are read directly from configuration/cache files unless explicitly marked as computed by Lucid's `Theme.qml` / `sync-sddm.sh`.

---

## 1. Master Material 3 Palette (`~/.cache/quickshell/matugen.json` & `~/.config/lucid/themes/high-contrast-wb/quickshell.json`)

| Role | HEX | RGB | Hyprland `colors.conf` ARGB |
| --- | --- | --- | --- |
| `source_color` | `#ffffff` | `rgb(255, 255, 255)` | `0xffffffff` |
| `primary` | `#ffffff` | `rgb(255, 255, 255)` | `0xffffffff` |
| `on_primary` | `#000000` | `rgb(0, 0, 0)` | `0xff000000` |
| `primary_container` | `#2e2e2e` | `rgb(46, 46, 46)` | `0xff2e2e2e` |
| `on_primary_container` | `#ffffff` | `rgb(255, 255, 255)` | `0xffffffff` |
| `inverse_primary` | `#333333` | `rgb(51, 51, 51)` | `0xff333333` |
| `secondary` | `#cccccc` | `rgb(204, 204, 204)` | `0xffcccccc` |
| `on_secondary` | `#000000` | `rgb(0, 0, 0)` | `0xff000000` |
| `secondary_container` | `#262626` | `rgb(38, 38, 38)` | `0xff262626` |
| `on_secondary_container` | `#ffffff` | `rgb(255, 255, 255)` | `0xffffffff` |
| `tertiary` | `#9e9e9e` | `rgb(158, 158, 158)` | `0xff9e9e9e` |
| `on_tertiary` | `#000000` | `rgb(0, 0, 0)` | `0xff000000` |
| `tertiary_container` | `#222222` | `rgb(34, 34, 34)` | `0xff222222` |
| `on_tertiary_container` | `#ffffff` | `rgb(255, 255, 255)` | `0xffffffff` |
| `error` | `#e0e0e0` | `rgb(224, 224, 224)` | `0xffe0e0e0` |
| `on_error` | `#000000` | `rgb(0, 0, 0)` | `0xff000000` |
| `error_container` | `#333333` | `rgb(51, 51, 51)` | `0xff333333` |
| `on_error_container` | `#ffffff` | `rgb(255, 255, 255)` | `0xffffffff` |
| `surface` / `surface_dim` / `surface_container_lowest` | `#000000` | `rgb(0, 0, 0)` | `0xff000000` |
| `surface_container_low` | `#0a0a0a` | `rgb(10, 10, 10)` | `0xff0a0a0a` |
| `surface_container` | `#111111` | `rgb(17, 17, 17)` | `0xff111111` |
| `surface_container_high` | `#1a1a1a` | `rgb(26, 26, 26)` | `0xff1a1a1a` |
| `surface_variant` | `#1c1c1c` | `rgb(28, 28, 28)` | `0xff1c1c1c` |
| `surface_container_highest` | `#262626` | `rgb(38, 38, 38)` | `0xff262626` |
| `surface_bright` | `#2e2e2e` | `rgb(46, 46, 46)` | `0xff2e2e2e` |
| `on_surface` | `#ffffff` | `rgb(255, 255, 255)` | `0xffffffff` |
| `on_surface_variant` | `#d9d9d9` | `rgb(217, 217, 217)` | `0xffd9d9d9` |
| `outline` | `#808080` | `rgb(128, 128, 128)` | `0xff808080` |
| `outline_variant` | `#3d3d3d` | `rgb(61, 61, 61)` | `0xff3d3d3d` |
| `inverse_surface` | `#ffffff` | `rgb(255, 255, 255)` | `0xffffffff` |
| `inverse_on_surface` | `#000000` | `rgb(0, 0, 0)` | `0xff000000` |
| `shadow` / `scrim` | `#000000` | `rgb(0, 0, 0)` | `0xff000000` |

---

## 2. Lucid Shell Derived Runtime Tokens (Verified from `Theme.qml` & SDDM Sync)

Computed by Lucid Shell (`Theme.qml`) with `blurAmount = 0.5` (`lucidbar/blur.json`) and `accentPunch = 1.05` (`prefs.json`), verified in `/usr/share/sddm/themes/lucid/users/alexps-mx/theme.conf`:

| Token | Value | Notes |
| --- | --- | --- |
| `bg` (frosted panel/bar/widget fill) | `rgba(17, 17, 17, 0.575)` (`#111111` at `alpha = 1 - 0.5 * 0.85 = 0.575`) | Computed by `Theme.qml:181` |
| `bgOpaque` / `card` | `#111111` | `surface_container` |
| `cardLow` (`bgSunken`) | `#0a0a0a` | `surface_container_low` |
| `cardMid` (`bgTile`) | `#1a1a1a` | `surface_container_high` |
| `cardHigh` (`bgHigh` / `bgHover`) | `#262626` | `surface_container_highest` |
| `text` | `#ffffff` | `on_surface` |
| `subtext` | `#d9d9d9` | `on_surface_variant` |
| `subtextDim` | `#9e9e9e` | Derived muted text |
| `accent` / `accentHover` | `#ffffff` / `#ffffff` | Primary accent |
| `fgAccent` / `fgError` / `fgSuccess` | `#303030` | Unified ink on filled badges/chips |
| `accentMuted` | `#ececec` | — |
| `accentContainer` / `errorContainer` / `wrongContainer` | `#474747` | — |
| `fgAccentContainer` / `fgErrorContainer` | `#e2e2e2` | — |
| `altContainer` / `fgAltContainer` / `altAccent` | `#686868` / `#f3f3f3` / `#c6c6c6` | — |
| `outline` / `outlineStrong` / `hairline` | `#3d3d3d` / `#808080` / `#733d3d3d` (`rgba(61,61,61,0.45)`) | — |
| `divider` | `rgba(61, 61, 61, 0.55)` | `Theme.qml:241` |
| `scrim` | `rgba(0, 0, 0, 0.50)` | `Theme.qml:229` |
| `success` | `#7adaa2` | Semantic status green (derived) |
| `warning` | `#ddc57c` | Semantic status amber (derived) |
| `error` / `errorHover` | `#e0e0e0` / `#f1f1f1` | Monochrome error role |
| State overlays (`Theme.qml`) | Hover `0.08`, Focus `0.10`, Pressed `0.10`, Dragged `0.16`, Disabled content `0.38`, Disabled container `0.12` | Opacity multipliers |

---

## 3. Hyprland Window & Border Colors

From `~/.config/hypr/modules/decorations.lua`, `modules/misc.lua`, and `lucid-settings.lua`:
- **Active window border:** `rgb(ffffff)` (read from `matugen.json` -> `primary`)
- **Inactive window border:** `rgb(3d3d3d)` (read from `matugen.json` -> `outline_variant`)
- **Pinned window border:** `rgba(ffffffff) rgba(ffffffff)` (`size = 2`)
- **Background fill (`misc.background_color`):** `0xff000000` (`#000000`)
- **Shadow color (disabled):** `rgba(00000099)` (`rgba(0, 0, 0, 0.60)`)

---

## 4. GTK 3/4, Qt6ct & KDE Colors

- **GTK 3 & GTK 4 (`~/.config/gtk-{3,4}.0/colors.css`):**
  - `accent_color` / `accent_bg_color`: `#ffffff` | `accent_fg_color`: `#000000`
  - `window_bg_color` / `headerbar_bg_color` / `popover_bg_color` / `view_bg_color` / `card_bg_color` / `sidebar_bg_color`: `#000000`
  - `*_fg_color`: `#ffffff`
- **Qt6ct (`~/.config/qt6ct/colors/lucid.conf`, ARGB):**
  - Active/Inactive: Window `#ff000000`, Base `#ff0a0a0a`, AlternateBase `#ff111111`, Button `#ff1a1a1a`, Light/ToolTipBase `#ff262626`, Text/WindowText/ButtonText `#ffffffff`, Highlight `#ffffffff`, HighlightedText `#ff000000`, LinkVisited `#ff9e9e9e`, PlaceholderText `#ffd9d9d9`.
  - Disabled text: `#ff808080`, Disabled Highlight `#ff262626`.
- **KDE (`~/.local/share/color-schemes/Lucid.colors`, RGB):** Matches Qt6ct (`Window` `0,0,0`, `View` `10,10,10`, `Button` `26,26,26`, `Tooltip` `38,38,38`, `Selection` bg `255,255,255` / fg `0,0,0`).

---

## 5. Terminal (`WezTerm` & `Kitty`) & `Starship` Colors

Read from `~/.config/wezterm/lucid-colors.conf` (independent, auto-reloaded by WezTerm) and `~/.config/starship.toml`:
- **Background:** `#000000` (at opacity `0.40` from `lucid-glass.conf`) | **Foreground:** `#ffffff`
- **Cursor:** `#ffffff` (text `#000000`) | **Selection:** bg `#262626`, fg `#ffffff`
- **Active Tab:** bg `#ffffff`, fg `#000000` (Bold) | **Inactive Tab:** bg `#1c1c1c`, fg `#ffffff`
- **ANSI 0–15:**
  - `0` `#000000` | `8` `#1c1c1c`
  - `1` `#e0e0e0` | `9` `#e0e0e0`
  - `2` `#ffffff` | `10` `#ffffff`
  - `3` `#cccccc` | `11` `#cccccc`
  - `4` `#9e9e9e` | `12` `#9e9e9e`
  - `5` `#9e9e9e` | `13` `#9e9e9e`
  - `6` `#cccccc` | `14` `#cccccc`
  - `7` `#ffffff` | `15` `#ffffff`
- **Starship (`[palettes.colors]`):** `color1` `#ffffff`, `color2` `#000000`, `color3` `#d9d9d9`, `color4` `#111111`, `color5/6/7` `#000000`, `color8/9` `#ffffff`.

---

## 6. Neovim & Herdr Cyberpunk-Neon Palettes (Intentional TUI Overrides)

### Neovim (`~/.config/nvim/init.lua` over `oxocarbon.nvim`, transparent background)
- **Base UI:** Normal `#E6E9EF`, NormalNC `#9AA4B2`, Cursor `#07090F` on `#00F0FF`, CursorLine `#101624`, CursorLineNr `#00F0FF`, LineNr `#5C677D`, Visual `#FFFFFF` on `#1B263B`, Search `#07090F` on `#FFE600`, IncSearch `#07090F` on `#00F0FF`, FloatBorder `#00C8FF`, WinSeparator `#1B263B`, Pmenu `#E6E9EF` on `#0B101B`.
- **Syntax:** Comment `#747B95` (italic), String `#FCEE09`, Number/Boolean `#FFB800`, Constant/Keyword `#8F00FF` (bold), Identifier/Variable `#00D9FF`, Function `#00FF9F`, Operator/Delimiter `#FF00A0`, Type `#00A6FF`, PreProc/Include `#00C8FF`, Error `#FF375F`.
- **Markdown Headings (fg / bg):** H1 `#00F0FF`/`#0E2433`, H2 `#00FF9F`/`#0D2B22`, H3 `#8F00FF`/`#1F1233`, H4 `#FCEE09`/`#2B280D`, H5 `#FF00A0`/`#2E0D22`, H6 `#00A6FF`/`#0D2033`.
- **Lualine Mode Badges (`fg #07090F`):** Normal `#FF00A0`, Insert `#00FF9F`, Visual `#FCEE09`, Replace `#FF375F`, Command `#00D9FF`.
- **Neovim Terminal ANSI 0–15:** `#07090F`, `#E60000`, `#00C853`, `#FFB800`, `#0077FF`, `#6A00FF`, `#00C8FF`, `#9AA4B2`, `#5C677D`, `#FF1E1E`, `#00FF41`, `#FFE600`, `#00A6FF`, `#8F00FF`, `#00F0FF`, `#FFFFFF`.

### Herdr (`~/.config/herdr/config.toml` — `Cyberpunk-Neon`)
- **Panels/Sidebar:** `"reset"` (transparent) | **Active Row:** `#171D16` | **Selection:** `#253814` | **Borders (`surface_dim`):** `#303A29`
- **Text:** `#E5EBDD` | **Muted (`subtext0`/`overlay0`):** `#788273`
- **Accents:** Primary `#C6FF36` (`accent`/`yellow`), Secondary `#8DFF00` (`green`/`mauve`/`overlay1`), Teal `#5CE68A`, Blue `#7AE582`, Peach `#D9FF54`, Red `#FF4D6D`.

---

## 7. Other Custom User Themes Available (`~/.config/lucid/themes/`)

| Theme ID | Swatch Bg | Primary Accent | Secondary | Tertiary | Error | Status |
| --- | --- | --- | --- | --- | --- | --- |
| `high-contrast-wb` | `#000000` | `#ffffff` | `#cccccc` | `#9e9e9e` | `#e0e0e0` | **Active** |
| `high-contrast-blue` | `#000000` | `#00a6ff` | `#47c8ff` | `#00e676` | `#ff3b5c` | Installed (inactive) |
| `high-contrast-green` | `#000000` | `#00e676` | `#4dff9e` | `#00d4ff` | `#ff3b5c` | Installed (inactive) |
| `high-contrast-red` | `#000000` | `#ff3333` | `#ff6b6b` | `#ffaa00` | `#ff1744` | Installed (inactive) |
