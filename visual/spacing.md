# Spacing, Gaps, Padding & Margins

All values below are extracted directly from active configuration files and verified against live `hyprctl getoption`.

---

## 1. Hyprland Window Gaps & Borders

| Property | Base Module (`decorations.lua`) | Active Override (`lucid-settings.lua`) | Live Runtime (`hyprctl getoption`) |
| --- | --- | --- | --- |
| `general:gaps_in` | `2 px` | — | **`2 2 2 2` px** (effective gap between two tiled windows: `4 px` + borders) |
| `general:gaps_out` | `20 px` | **`16 px`** | **`16 16 16 16` px** |
| `general:border_size` | `2 px` | — | **`2` px** |
| Pinned window `border_size` | — | `2 px` | **`2` px** |
| Special workspace `gaps_out` (`lucid-specials.lua`) | — | `0` (inherits normal gaps) | Default (`16 px`) |
| Solo/maximized gap removal (`solo` in `lucid-settings.lua`) | — | Not enabled | Inactive |

*Verified client inset on `1280x800` monitor:* With `reserved top = 47 px`, `gaps_out = 16 px`, and `border_size = 2 px`, a single tiled window (`hyprctl clients`) sits at `x = 18` (`16 + 2`), `y = 65` (`47 + 16 + 2`), width `1244` (`1280 - 2*18`), height `717` (`800 - 47 - 2*18`).

---

## 2. Lucid Shell Bar, Dock & Launcher Spacing (`prefs.json`)

| Component | Setting | Value |
| --- | --- | --- |
| **Top Bar** | `barTopMargin` | `17 px` (scaled by `uiScale = 0.9`) |
| **Top Bar** | `barSideMargin` | `28 px` |
| **Top Bar** | `barSpacing` (between islands/pills) | `8 px` |
| **Top Bar** | `barZoneGap` (between left/center/right zones) | `26 px` |
| **Top Bar** | `barPopupGap` (gap between bar and popups) | `10 px` |
| **Top Bar** | `barHoverGrow` | `4 px` |
| **Top Bar** | `barNotchFlare` | `33 px` |
| **Bottom Dock** | `dockBottomMargin` | `13 px` |
| **Bottom Dock** | `dockIconPadding` | `3 px` |
| **Bottom Dock** | `dockSpacing` (between icons) | `9 px` |
| **Bottom Dock** | `dockSplitGap` (pinned vs running divider gap) | `8 px` |
| **Bottom Dock** | `dockNotchFlare` | `40 px` |
| **Shell Global** | `shellGap` | `0 px` |
| **Launcher** | `launcherDensity` | `"compact"` (`launcherRows = 9`, `launcherContentScale = 0.8`) |

---

## 3. Terminal, Editor & Custom Popup Padding

| Component | Property | Value | Source |
| --- | --- | --- | --- |
| **WezTerm** | `window_padding` (left / right / top / bottom) | `25 / 25 / 25 / 25 px` | `~/.config/wezterm/wezterm.lua` |
| **Kitty** | `window_padding_width` | `25 px` | `~/.config/kitty/kitty.conf` |
| **Herdr** | `pane_gaps` | `false` (`0`) | `~/.config/herdr/config.toml` |
| **Herdr** | `ui.sidebar.agents.row_gap` / `spaces.row_gap` | `0` | `~/.config/herdr/config.toml` |
| **Herdr** | `tab_bar_right_separator` | `"  │  "` | `~/.config/herdr/config.toml` |
| **`win-menu.py` (`Alt+Space`)** | `.menu-card` padding / `.menu-item` padding / card spacing / row spacing | `6px` / `6px 12px` / `2px` / `12px` | `user-scripts/win-menu.py` |
| **`snap-layouts.py` (`Super+Z`)** | `.panel` padding / `.item-btn` padding / outer spacing / column spacing / btn spacing | `14px 16px` / `5px 10px` / `10px` / `14px` / `4px` | `user-scripts/snap-layouts.py` |
| **Fastfetch** | `logo.padding.top` / `title.keyWidth` | `2` / `10` | `fastfetch/config.jsonc` |
