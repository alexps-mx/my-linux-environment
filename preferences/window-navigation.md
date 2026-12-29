# Window & Workspace Navigation Preferences

Observed behavior across Hyprland (`modules/layout.lua`, `modules/gestures.lua`, `modules/specials.lua`, `hypr-user.lua`, `user-scripts/`) and Lucid Shell.

---

## 1. Tiling & Layout Behavior

- **Default Tiling Layout:** `dwindle` (`preserve_split = true`, `split_width_multiplier = 1.5`).
- **Secondary Available Layouts (via `Super+Z` `snap-layouts.py`):**
  - `dwindle`
  - `master` (Left 50/60/70%, Right 60%, Top 55%, Bottom 55%, Center 3-column 55%; default `new_status = "master"`)
  - `scrolling` (Column widths 50%, 67%, 33%; `fullscreen_on_one_column = true`)
  - `monocle` (full-area stacked)
- **Split Toggle:** `Super + BackSpace` toggles dwindle split orientation.
- **Focus Behavior:** `follow_mouse = 1` (focus follows cursor movement across windows).

---

## 2. Window Focus, Swapping & Floating

| Action | Shortcut | Behavior |
| --- | --- | --- |
| **Directional Focus** | `Super + H / J / K / L` | Vim-direction focus left / down / up / right |
| **Directional Swap** | `Super + Ctrl + H / J / K / L` | Swap tiled window with neighbor |
| **Toggle Float** | `Super + Space` | Toggles floating; when floated, resizes to `1366x768` and centers |
| **Mouse Drag / Resize** | `Super + Left Drag` / `Super + Right Drag` | Move or resize window directly |
| **Close Window** | `Alt + F4` | Closes active exclusive Lucid sheet first if open, otherwise closes active window |
| **All-Workspace Switcher** | `Ctrl + Alt + Tab` / `Ctrl + Alt + Shift + Tab` | Opens Lucid visual window switcher across every workspace |

---

## 3. Windows-Style Snapping, Maximize Steps & System Menu (`hypr-user.lua`)

### Exact Snapping (Floating, Bar & Gap Aware)
- `Super + Left` / `Super + Right`: Unfullscreens if needed, floats window, and snaps to exact left/right half of the monitor work area (respecting top bar reserved `47 px`, `gaps_out = 16`, `gaps_in = 2`, `border_size = 2`).
- `Super + Z` (`snap-layouts.py`): Visual 3-column overlay offering:
  1. **12 Hyprland layout presets** (`dwindle`, `master`, `scrolling`, `monocle`)
  2. **15 Active-window snap zones** (halves, thirds, two-thirds, quarters, centered 80% / 62%)
  3. **6 Workspace multi-window presets** (`2 cols`, `Master+Stack 62/38`, `3 cols`, `2×2 grid`, `2 rows`, `Re-tile all`)

### Two-Step Maximize / Unmaximize (`Super + Up` / `Super + Down`)
- **`Super + Up`:**
  1. Normal -> Maximized (`fullscreen_state internal=1, client=0`: fills work area **without covering the top Lucid bar**).
  2. Maximized -> Fullscreen (`internal=2, client=0`: covers entire screen including bar, **keeping the app's own UI chrome visible**).
- **`Super + Down`:** Steps back down cleanly (`internal=2 -> internal=1 -> normal`).
- **`F11`:** Direct compositor fullscreen toggle (`mode="fullscreen"`).

### Windows-Style `Alt + Space` Menu (`win-menu.py`) & Interactive Submaps
- `Alt + Space` opens a GTK3 Layer-Shell menu anchored near the active window's top-left corner:
  - `R` Restore | `M` Move (floating only -> `user_win_move` submap) | `S` Size (non-fullscreen -> `user_win_size` submap) | `N` Minimize (moves to `special:special`) | `X` Maximize | `C` Close (`Alt+F4`).
- In `user_win_move` / `user_win_size`:
  - `Arrows`: ±30 px | `Shift+Arrows`: ±90 px | `Ctrl+Arrows`: ±8 px
  - `Enter`: Commit | `Esc`: Cancel and **revert to exact original coordinates/dimensions**.

---

## 4. Workspaces, Scratchpads & Gestures

- **Persistent Workspaces:** Workspaces `1` through `6` are pre-created and persistent (`modules/gestures.lua`, `prefs.json` `workspacesShown: 6`).
- **Workspace Navigation:**
  - `Super + 1..0` (focus 1–10), `Super + Shift + 1..0` (move window to 1–10)
  - `Super + Ctrl + Left / Right` & `Super + Mouse Wheel Up/Down` (existing workspaces `e-1`/`e+1`)
  - `Alt + Tab` / `Alt + Shift + Tab` (sequential workspaces `+1`/`-1`, including empty)
  - `Super + Tab` (Lucid Workspace Overview)
- **Special Scratchpad Workspaces (`lucid-specials.lua`):**
  - Dimmed background (`dim = 0.2`), `keep = true`, `hide_on_switch = false`, `blur = false`.
  - `Super + Shift + S`: Toggle `special:special` scratchpad (or hide active special workspace).
  - `Super + Alt + S`: Stash focused window into `special:special` or return it to the underlying workspace.
  - Dedicated named specials: `special:music` (`Super+Shift+M`), `special:comms` (`Super+Shift+D`), `special:todo` (`Super+Shift+R`), `special:sysmon` (`Ctrl+Shift+Esc`, auto-launches `htop` in `kitty --class lucid.htop`).
- **Touchpad Gestures:**
  - 3-finger or 4-finger horizontal swipe -> switch workspace (`distance=200`, `cancel_ratio=0.15`, `min_speed=10`).
  - 3-finger swipe down / up -> open / close Lucid Workspace Overview.
