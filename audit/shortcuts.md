# Centralized Keyboard Shortcuts Audit

**Audit Date:** 2026-12-28  
**Priority:** Highest — Cross-layer inventory of every identifiable keyboard and mouse-modifier shortcut across Hyprland, Lucid Shell, terminals, shells, multiplexers, Neovim, file managers, and desktop apps.

---

## 1. Summary Statistics

| Layer / Component | Active Shortcuts Documented | Inactive / Disabled | Source File(s) |
| --- | ---: | ---: | --- |
| **Hyprland + Lucid Global (`keybinds.json`)** | 94 (incl. 20 workspace 1–10 expansions & 4 mouse binds) | 3 (`F9`, `F10`, `F12`) | `~/.config/lucid/keybinds.json`, verified via `hyprctl binds -j` |
| **Hyprland Interactive Submaps (`user_win_move`, `user_win_size`, `lucid_capture`)** | 31 (15 + 15 + 1) | 0 | `~/.config/hypr/hypr-user.lua`, `modules/binds.lua` |
| **Hyprland Windows Text Bridge (`hypr-win-text.lua`)** | 1 (context-gated global `Ctrl+Y`) | 0 | `~/.config/hypr/hypr-win-text.lua` |
| **Hyprland Dynamic Cursor Finder (`plugins.lua`)** | 1 keyboard gesture (tap `Ctrl` ≤400ms) + 14 non-consuming mouse monitors | 0 | `~/.config/hypr/modules/plugins.lua` |
| **Hyprland XKB Layout Toggle (`input.lua`)** | 1 (`Alt+Shift`, single `us` layout active) | 0 | `~/.config/hypr/modules/input.lua` |
| **Hyprland Touchpad Gestures (`gestures.lua`)** | 4 (3/4-finger horiz, 3-finger down/up) | 4 commented out | `~/.config/hypr/modules/gestures.lua` |
| **Custom Overlay Popups (`win-menu.py`, `snap-layouts.py`)** | 11 (`Alt+Space` menu keys + `Esc`) | 0 | `~/.config/hypr/user-scripts/*.py` |
| **Lucid Shell Internal UIs (Lumen, Lens, Switcher, Session, Shot)** | ~86 | 0 | `~/.config/quickshell/lucid*/` |
| **WezTerm (Active Terminal)** | 2 custom keybinds (`Ctrl+C` smart, `Super+V` paste) + 12 mouse bindings (+ built-in defaults) | 0 | `~/.config/wezterm/wezterm.lua` |
| **tmux** | 0 (removed `~/.tmux.conf`; backed up in `backups/2026-12-28/home/.tmux.conf`) | Package removal pending | — |
| **Herdr (0.9.5)** | 6 custom overrides (`prefix = ctrl+space`, `Alt+h/j/k/l`, `prefix+y`) — unchanged | 0 | `~/.config/herdr/config.toml` |
| **Bash / Readline (`/etc/inputrc`)** | 15 explicit bindings (+ Emacs defaults) | 0 | `/etc/inputrc` |
| **Neovim (`init.lua`)** | 54 custom mappings (global + Snacks + Yazi + NvimTree + Markdown) | 1 disabled (`neo-tree` `<leader>e`) | `~/.config/nvim/init.lua` |
| **Dolphin (`Windows Explorer` scheme)** | 74 actions (many multi-chord) | 0 | `~/.local/share/dolphin/shortcuts/Windows Explorer` |
| **Inactive Legacy `win11/` Module** | 0 | ~56 (entire module unloaded) | `~/.config/hypr/win11/keybinds.lua` |

**Total active live Hyprland compositor binds verified by `hyprctl binds -j`:** `140` entries (94 from `keybinds.json` + 1 `lucid_capture` + 14 `dynamic-cursors` non-consuming mouse hooks + 15 `user_win_move` + 15 `user_win_size` + 1 `hypr-win-text` `Ctrl+Y`).

---

## 2. Hyprland + Lucid Shell Global Shortcuts (`~/.config/lucid/keybinds.json`)

Verified active via `/run/user/1000/lucid-keybinds-status.json` (`"total":94, "applied":94, "failed":[]`) and `hyprctl binds -j`. All entries below are **Global**.

### 2.1 Lucid Shell Overlays, Panels & System

| Key Combination | Action Performed | Category | Type / Target | Flags | Active | Conflicts / Notes |
| --- | --- | --- | --- | --- | --- | --- |
| `Super` (tap `Super_L`) | Toggle Lucid App Launcher | Lucid | `qs ipc call launcher toggle` | `release` | Yes | None |
| `Super + P` | Open Lucid Command Launcher | Lucid | `qs ipc call launcher command` | — | Yes | None |
| `Super + B` | Open Lucid Wallpaper Picker | Lucid | `qs ipc call launcher wallpaper` | — | Yes | None |
| `Super + T` | Open Lucid Theme Picker | Lucid | `qs ipc call launcher theme` | — | Yes | None |
| `Super + V` | Open Lucid Clipboard History | Lucid | `qs ipc call launcher clipboard` | — | Yes | None |
| `Super + I` | Toggle Lucid Settings | Lucid | `qs ipc call settings toggle` | — | Yes | None |
| `Super + .` (`period`) | Toggle Lucid Emoji Picker (`lucidmoji`) | Lucid | `qs ipc call moji toggle` | — | Yes | None |
| `Super + Ctrl + O` | Toggle On-Screen Keyboard | Lucid | `qs ipc call keyboard toggle` | — | Yes | None |
| `Super + /` (`slash`) | Toggle Keybinds Cheat Sheet | Lucid | `qs ipc call keybinds toggle` | — | Yes | None |
| `Super + Tab` | Toggle Workspace Overview | Lucid | `qs ipc call workspaces toggle` | — | Yes | None |
| `Super + W` | Toggle Clock Popup | Lucid | `qs ipc call clock toggle` | — | Yes | None |
| `Super + N` | Toggle Notifications Panel | Lucid | `qs ipc call notifs toggle` | — | Yes | None |
| `Super + A` | Toggle Quick Settings (Control Centre) | Lucid | `qs ipc call controlcentre toggle` | — | Yes | None |
| `Ctrl + Alt + Delete` | Toggle Session Screen (Lock/Sleep/Logout/Reboot/Shutdown) | Lucid | `qs ipc call session toggle` | — | Yes | None |
| `Super + R` | Reload Hyprland and restart Lucid Shell | Lucid | `~/.config/hypr/scripts/reload.sh` | — | Yes | None |
| `Super + M` | Exit Hyprland | Windows | `hyprshutdown` fallback `hyprctl dispatch 'hl.dsp.exit()'` | — | Yes | `hyprshutdown` not installed; fallback unverified |

### 2.2 Application Launching

| Key Combination | Action Performed | Target | Active | Conflicts / Notes |
| --- | --- | --- | --- | --- |
| `Super + Return` | Open new terminal window | `xdg-terminal-exec` -> **WezTerm** | Yes | None |
| `Super + E` | Open file manager | `dolphin` (**KDE Dolphin**) | Yes | Sole file manager (also `inode/directory` default & Dock pin) |
| `F9` | Open terminal (`xdg-terminal-exec`) | Disabled in `keybinds.json` | **No** (`enabled: false`) | Avoids conflict with Dolphin `F9` / Lumen `F9` |
| `F10` | Lock screen (`qs ipc call lock lock`) | Disabled in `keybinds.json` | **No** (`enabled: false`) | Avoids conflict with GTK/Dolphin `F10` menu |
| `F12` | Open `gnome-calculator` | Disabled in `keybinds.json` | **No** (`enabled: false`) | Avoids conflict with browser DevTools / Dolphin `F12` |

### 2.3 Window Management & Navigation

| Key Combination | Action Performed | Implementation | Flags | Active | Conflicts / Notes |
| --- | --- | --- | --- | --- | --- |
| `Alt + F4` | Close active window (or close exclusive Lucid sheet if open) | `close_over_sheet(hl.dsp.window.close())` | — | Yes | Smart sheet-aware wrapper in `modules/binds.lua` |
| `Ctrl + Alt + Tab` | Window switcher forward (all workspaces) | `qs ipc call switcher next` | — | Yes | Replaces Windows `Alt+Tab` (see `Alt+Tab` below) |
| `Ctrl + Alt + Shift + Tab` | Window switcher backward (all workspaces) | `qs ipc call switcher prev` | — | Yes | — |
| `Super + Space` | Toggle floating; if floating, resize to `1366x768` and center | Inline Lua in `keybinds.json` | — | Yes | Note: `1366x768` exceeds current `1280x800` VM screen width |
| `F11` | Toggle fullscreen | `hl.dsp.window.fullscreen({mode="fullscreen", action="toggle"})` | — | Yes | **CONFLICT:** Intercepts `F11` before Firefox, Dolphin (`show_information_panel`), and Lens (`setImmersive`) |
| `Super + Up` | 2-step Maximize: `normal -> maximized (respects bar) -> true fullscreen (client=0)` | `UserWin.maximize()` (`hypr-user.lua`) | — | Yes | Preserves app UI chrome (`client=0`) |
| `Super + Down` | 2-step Unmaximize: `true fullscreen -> maximized -> normal` | `UserWin.unmaximize()` (`hypr-user.lua`) | — | Yes | — |
| `Super + Left` | Snap active window to exact left half (floating, respects bar & gaps) | `UserWin.snap("left")` (`hypr-user.lua`) | — | Yes | — |
| `Super + Right` | Snap active window to exact right half (floating, respects bar & gaps) | `UserWin.snap("right")` (`hypr-user.lua`) | — | Yes | — |
| `Alt + Space` | Open Windows-style Window System Menu (`R/M/S/N/X/C`) | `python3 ~/.config/hypr/user-scripts/win-menu.py` | — | Yes | Intercepts `Alt+Space` globally |
| `Super + Z` | Open Snap Layouts & Hyprland Layout Presets overlay | `python3 ~/.config/hypr/user-scripts/snap-layouts.py` | — | Yes | — |
| `Super + H / J / K / L` | Focus window Left / Down / Up / Right (Vim directions) | `hl.dsp.focus({direction=...})` | — | Yes | Note: `Super+L` is Focus Right, NOT Lock Screen |
| `Super + Ctrl + H / J / K / L` | Swap window Left / Down / Up / Right | `hl.dsp.window.swap({direction=...})` | — | Yes | — |
| `Super + BackSpace` | Toggle dwindle split direction | `hl.dsp.layout("togglesplit")` | — | Yes | — |
| `Super + Mouse Left (272)` | Move window (drag) | `hl.dsp.window.drag()` | `mouse` | Yes | — |
| `Super + Mouse Right (273)` | Resize window (drag) | `hl.dsp.window.resize()` | `mouse` | Yes | — |

### 2.4 Workspaces & Special Scratchpads

| Key Combination | Action Performed | Implementation | Active | Conflicts / Notes |
| --- | --- | --- | --- | --- |
| `Super + 1..9, 0` | Switch to workspace `1..10` (`0` = workspace 10) | `hl.dsp.focus({workspace={n}})` (`each: workspace`) | Yes | Workspaces 1–6 are persistent |
| `Super + Shift + 1..9, 0` | Move active window to workspace `1..10` | `hl.dsp.window.move({workspace={n}})` (`each: workspace`) | Yes | — |
| `Super + Ctrl + Right` | Next existing workspace (`e+1`) | `hl.dsp.focus({workspace="e+1"})` | Yes | Matches Windows Virtual Desktop switching |
| `Super + Ctrl + Left` | Previous existing workspace (`e-1`) | `hl.dsp.focus({workspace="e-1"})` | Yes | Matches Windows Virtual Desktop switching |
| `Alt + Tab` | Next workspace including empty (`+1`) | `hl.dsp.focus({workspace="+1"})` | Yes | **Notable:** Remaps traditional `Alt+Tab` to workspace cycling |
| `Alt + Shift + Tab` | Previous workspace including empty (`-1`) | `hl.dsp.focus({workspace="-1"})` | Yes | — |
| `Super + Wheel Down` | Next existing workspace (`e+1`) | `hl.dsp.focus({workspace="e+1"})` | Yes | — |
| `Super + Wheel Up` | Previous existing workspace (`e-1`) | `hl.dsp.focus({workspace="e-1"})` | Yes | — |
| `Super + Shift + S` | Toggle scratchpad (`special:special`), or hide whichever special workspace is open | `specials.scratchpad()` | Yes | — |
| `Super + Alt + S` | Stash active window into `special:special`, or return it to normal workspace | `specials.stash()` | Yes | — |
| `Super + Shift + M` | Toggle `special:music` workspace | `specials.toggle("music")` | Yes | No app configured yet |
| `Super + Shift + D` | Toggle `special:comms` workspace | `specials.toggle("comms")` | Yes | No app configured yet |
| `Super + Shift + R` | Toggle `special:todo` workspace | `specials.toggle("todo")` | Yes | No app configured yet |
| `Ctrl + Shift + Escape` | Toggle `special:sysmon` (launches `htop` in Kitty if not running) | `specials.toggle("sysmon")` | Yes | Windows Task Manager shortcut |

### 2.5 Function Keys, Media Keys & Screenshots

| Key Combination | Action Performed | Command | Flags | Active | Conflicts / Notes |
| --- | --- | --- | --- | --- | --- |
| `F1` | Toggle audio output mute | `wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle` | `locked` | Yes | **CONFLICT:** Intercepts `F1` from Neovim (`NvimTree`/`yazi` help) & Dolphin (`help_contents`) |
| `F2` | Volume down 5% | `wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-` | `locked`, `repeating` | Yes | **CONFLICT:** Intercepts `F2` Rename in Dolphin, Lumen, and Lens |
| `F3` | Volume up 5% (cap 100%) | `wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+` | `locked`, `repeating` | Yes | **CONFLICT:** Intercepts `F3` in Dolphin (`split_view_menu`) & Firefox (Find Next) |
| `F4` | Toggle microphone mute | `wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle` | `locked` | Yes | **CONFLICT:** Intercepts `F4` in Dolphin (`show_terminal_panel`) |
| `F5` | Brightness down 5% | `brightnessctl -e4 -n2 set 5%-` | `locked`, `repeating` | Yes | **CONFLICT:** Intercepts `F5` Refresh in Firefox, Dolphin, Lumen & Slideshow in Lens |
| `F6` | Brightness up 5% | `brightnessctl -e4 -n2 set 5%+` | `locked`, `repeating` | Yes | **CONFLICT:** Intercepts `F6` in Firefox (focus URL bar) & Dolphin (`editable_location`) |
| `F8` | Toggle all wireless radios | `rfkill toggle all` | `locked` | Yes | **CONFLICT:** Intercepts `F8` in Dolphin (`show_information_panel`) |
| `XF86AudioMute` | Toggle audio output mute | `wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle` | `locked` | Yes | Redundant with `F1` |
| `XF86AudioLowerVolume` | Volume down 5% | `wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-` | `locked`, `repeating` | Yes | Redundant with `F2` |
| `XF86AudioRaiseVolume` | Volume up 5% (cap 100%) | `wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+` | `locked`, `repeating` | Yes | Redundant with `F3` |
| `XF86AudioMicMute` | Toggle microphone mute | `wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle` | `locked` | Yes | Redundant with `F4` |
| `XF86MonBrightnessDown` | Brightness down 5% | `brightnessctl -e4 -n2 set 5%-` | `locked`, `repeating` | Yes | Redundant with `F5` |
| `XF86MonBrightnessUp` | Brightness up 5% | `brightnessctl -e4 -n2 set 5%+` | `locked`, `repeating` | Yes | Redundant with `F6` |
| `XF86AudioNext` | Next media track | `qs ipc call media next` | `locked` | Yes | — |
| `XF86AudioPrev` | Previous media track | `qs ipc call media previous` | `locked` | Yes | — |
| `XF86AudioPlay` / `XF86AudioPause` | Play / pause media | `qs ipc call media playPause` | `locked` | Yes | — |
| `Print` | Region screenshot (LucidShot) | `qs ipc call snap toggle` | `locked` | Yes | — |
| `Super + Print` | Full screen screenshot | `qs ipc call screenshot full` | `locked` | Yes | — |
| `Super + D` | Region screenshot (LucidShot) | `qs ipc call snap toggle` | `locked` | Yes | Duplicate of `Print` |
| `Super + Shift + T` | Copy text from screen region (OCR via Tesseract) | `qs ipc call snap text` | `locked` | Yes | — |
| `Super + Shift + C` | Screen color picker (`hyprpicker`) | `qs ipc call snap color` | `locked` | Yes | — |

---

## 3. Hyprland Lua Submaps, Text Bridge, Cursor Finder & Custom Popups

### 3.1 Windows-Style Text Manipulation Bridge (`~/.config/hypr/hypr-win-text.lua`)

| Key Combination | Action Performed | Scope / Guard | Active | Conflicts / Notes |
| --- | --- | --- | --- | --- |
| `Ctrl + Y` | Sends `Ctrl + Shift + Z` (Linux Redo) to focused window | **Global EXCEPT** `+terminal`-tagged windows (WezTerm, Kitty, `lucid.htop`, 40+ terminal/GUI-Vim/Emacs classes), LibreOffice/OnlyOffice/WPS, and exclusive Wayland layers. Dynamically calls `redo_bind:set_enabled(false)` when excluded window gains focus. | **Yes** (context-gated) | Safe for terminals/Neovim/tmux. In Dolphin & Lens (which natively bind both `Ctrl+Y` and `Ctrl+Shift+Z`), it translates cleanly to the same Redo action. |

### 3.2 Interactive Window Move & Size Submaps (`~/.config/hypr/hypr-user.lua`)

Entered from `Alt+Space` -> `M` (`user_win_move`, floating windows only) or `S` (`user_win_size`, non-fullscreen windows).

| Submap | Key Combination | Action Performed | Flags | Active |
| --- | --- | --- | --- | --- |
| `user_win_move` | `Left / Right / Up / Down` | Move active floating window ±30 px | `repeating` | Yes (modal) |
| `user_win_move` | `Shift + Arrows` | Move active floating window ±90 px (fast) | `repeating` | Yes (modal) |
| `user_win_move` | `Ctrl + Arrows` | Move active floating window ±8 px (fine) | `repeating` | Yes (modal) |
| `user_win_move` | `Return` / `KP_Enter` | Commit position and exit submap | — | Yes (modal) |
| `user_win_move` | `Escape` | Cancel, revert to original coordinates, exit submap | — | Yes (modal) |
| `user_win_size` | `Left / Right / Up / Down` | Resize active window ±30 px | `repeating` | Yes (modal) |
| `user_win_size` | `Shift + Arrows` | Resize active window ±90 px (fast) | `repeating` | Yes (modal) |
| `user_win_size` | `Ctrl + Arrows` | Resize active window ±8 px (fine) | `repeating` | Yes (modal) |
| `user_win_size` | `Return` / `KP_Enter` | Commit size and exit submap | — | Yes (modal) |
| `user_win_size` | `Escape` | Cancel, revert exact original geometry, exit submap | — | Yes (modal) |
| `lucid_capture` | `Super + Escape` | Emergency exit from Lucid Settings key-recording submap (`modules/binds.lua`) | — | Yes (modal) |

### 3.3 Dynamic Cursor Finder & XKB Layout (`modules/plugins.lua`, `modules/input.lua`)

| Key / Gesture | Action Performed | Scope | Active | Notes |
| --- | --- | --- | --- | --- |
| Tap `Ctrl_L` or `Ctrl_R` alone (≤400 ms, no other key/button/wheel) | Magnify pointer 4× for 1000 ms (`Find the pointer`) | Global (non-consuming) | Yes | Listens on `input.keyboard.key` + 14 non-consuming mouse monitors (`mouse:272..276` press/release + `Ctrl+wheel`) |
| `Alt + Shift` | XKB keyboard layout group toggle (`grp:alt_shift_toggle`) | Global (XKB) | Configured (no-op with 1 layout `us`) | Ready if a second layout (e.g., `es`/`latam`) is added |

### 3.4 Custom GTK3 Layer-Shell Popup Shortcuts (`user-scripts/`)

| Popup | Key | Action | Active |
| --- | --- | --- | --- |
| `win-menu.py` (`Alt+Space`) | `R` / `M` / `S` / `N` / `X` / `C` | Restore / Move (floating only) / Size / Minimize (`special:special`) / Maximize / Close | Yes |
| `win-menu.py` (`Alt+Space`) | `Up` / `Down` / `Return` / `Escape` | Navigate enabled menu items, trigger selected, or dismiss | Yes |
| `snap-layouts.py` (`Super+Z`) | `Escape` / `Tab` / `Enter` | Dismiss overlay or navigate/select Hyprland Layout / Snap Zone / Workspace Preset buttons | Yes |

### 3.5 Touchpad Gestures (`~/.config/hypr/modules/gestures.lua`)

| Gesture | Action | Active |
| --- | --- | --- |
| 3-finger horizontal swipe | Switch workspaces (`workspace_swipe_distance = 200`, `cancel_ratio = 0.15`, `min_speed_to_force = 10`) | Yes (when touchpad present) |
| 4-finger horizontal swipe | Switch workspaces | Yes (when touchpad present) |
| 3-finger swipe down (`scale = 1.6`) | Open Lucid Workspace Overview (`qs ipc call workspaces open`) | Yes (when touchpad present) |
| 3-finger swipe up (`scale = 1.6`) | Close Lucid Workspace Overview (`qs ipc call workspaces close`) | Yes (when touchpad present) |

---

## 4. Terminal Emulators & Multiplexers

### 4.1 WezTerm (`~/.config/wezterm/wezterm.lua`) — Active Primary Terminal

| Key / Mouse | Action Performed | Scope | Active | Conflicts / Notes |
| --- | --- | --- | --- | --- |
| `Ctrl + C` | If text is selected: copy to Clipboard + PrimarySelection & clear selection. If nothing selected: send literal `Ctrl+C` (SIGINT) | WezTerm | Yes | Smart Windows/Linux bridge; preserves SIGINT |
| `Super + V` | Paste from Clipboard *(changed from `Ctrl+V` on 2026-12-28)* | WezTerm | Yes | **CONFLICT:** Hyprland global `SUPER+V` (Clipboard history) intercepts `Super+V` before WezTerm; Hyprland bind intentionally untouched pending user decision |
| `Left Click Release` (single/double/triple, with/without `Shift`/`Alt`) | Auto-copy selection to Clipboard + PrimarySelection (or open link on single click) | WezTerm | Yes | 8 mouse bindings |
| `Wheel Up / Down` (plain or `Shift`, normal screen) | Scroll ±2 lines (`scroll_lines = 2`) | WezTerm | Yes | Overrides Wayland high-delta pixel scroll |
| Built-in WezTerm defaults (`Ctrl+Shift+C/V/T/W/F/N/+/-/0`, etc.) | Standard WezTerm copy/paste/tabs/search/zoom | WezTerm | Yes (not overridden) | `disable_default_key_bindings` is NOT set |

### 4.2 Kitty — Deprecated (Pending Removal)
- No longer used by WezTerm, Dock, `Specials.qml`, `lucid-specials.lua`, or `modules/binds.lua`. Pending `sudo pacman -R kitty kitty-terminfo kitty-shell-integration`.

### 4.3 tmux — Removed
- `~/.tmux.conf` removed (preserved in `backups/2026-12-28/home/.tmux.conf`). Package pending `sudo pacman -R tmux`.

### 4.4 Herdr (`~/.config/herdr/config.toml`, Herdr `0.9.5`) — Unchanged

| Key Combination | Action Performed | Scope | Active | Conflicts / Notes |
| --- | --- | --- | --- | --- |
| `Ctrl + Space` | Herdr command prefix | Herdr | Yes | Former conflict with `tmux` resolved (tmux removed) |
| `Alt + h / j / k / l` | Focus pane Left / Down / Up / Right | Herdr | Yes | Intercepts `Alt+h/j/k/l` inside Herdr panes |
| `Prefix + y` | Maximize current pane and open `yazi` in temporary pane | Herdr | Yes | Custom `[[keys.command]]` |

---

## 5. Shells & Text Line Editing

### 5.1 Bash + GNU Readline (`/etc/inputrc`, no `~/.inputrc`)
Default **Emacs** editing mode is active (`Ctrl+A`/`E` line start/end, `Ctrl+W` kill word, `Ctrl+U`/`K` kill to start/end, `Ctrl+R` reverse history search, `Ctrl+L` clear screen, `Alt+B`/`F` word nav, `Ctrl+Y` yank — safely ignored by `hypr-win-text.lua` because WezTerm/Kitty are tagged `+terminal`). Explicit `/etc/inputrc` bindings:
- `Home` / `End` -> `beginning-of-line` / `end-of-line`
- `PageUp` / `PageDown` -> `beginning-of-history` / `end-of-history`
- `Delete` -> `delete-char`, `Insert` -> `quoted-insert`
- `Ctrl + Left` / `Ctrl + Right` / `Alt + Left` / `Alt + Right` -> `backward-word` / `forward-word`

### 5.2 Fish (`~/.config/fish/config.fish`)
No custom `bind` commands; uses stock Fish Emacs-style keybindings (`Ctrl+F`/`Right` accept autosuggestion, `Alt+Right` accept one word, `Ctrl+R` history pager, `Alt+Up`/`Down` token search).

---

## 6. Neovim (`~/.config/nvim/init.lua`)

Note: `mapleader` is NOT explicitly changed (remains Vim default `\`), while several mappings explicitly use `<Space>`.

### 6.1 Global Neovim Mappings

| Key Combination | Mode | Action Performed | Active | Conflicts / Notes |
| --- | --- | --- | --- | --- |
| `jj` | Insert | Exit Insert mode (`<Esc>`) | Yes | — |
| `Ctrl + [` | Terminal | Exit Terminal mode (`<C-\><C-n>`) | Yes | — |
| `Ctrl + h / j / k / l` | Normal | Focus Neovim window Left / Down / Up / Right (`<C-w>h/j/k/l`) | Yes | Note: `<C-k>` deleted in NvimTree buffer so global `<C-k>` works there too |
| `<Space>l` | Normal | Clear search highlight, `diffupdate`, and redraw | Yes | — |
| `<Space>e` | Normal | Toggle `NvimTree` | Yes | — |
| `<Space>E` | Normal | Locate current file in `NvimTree` | Yes | — |
| `<Space>y` | Normal, Visual | Open `Yazi` at current file | Yes | — |
| `<Space>Y` | Normal | Open `Yazi` in Neovim CWD | Yes | — |
| `Ctrl + Up` | Normal | Resume last `Yazi` session (`:Yazi toggle`) | Yes | — |
| `<leader>ff` (`\ff`) | Normal | `Snacks.picker.files()` | Yes | Uses default `\` leader |
| `<leader>fg` (`\fg`) | Normal | `Snacks.picker.grep()` | Yes | `ripgrep 16.0.0` verified (`/usr/bin/rg`, `rg=1`) |
| `<leader>fb` (`\fb`) | Normal | `Snacks.picker.buffers()` | Yes | — |
| `<leader>fh` (`\fh`) | Normal | `Snacks.picker.help()` | Yes | — |
| `<leader>e` | Normal | Toggle `neo-tree` | **No** | Plugin `neo-tree.nvim` has `enabled = false` |

### 6.2 Markdown Buffer-Local Mappings (`FileType markdown`)

| Key Combination | Mode | Action Performed | Active |
| --- | --- | --- | --- |
| `Tab` | Normal (markdown) | Toggle fold under cursor (`za`) | Yes |
| `Shift + Tab` | Normal (markdown) | Expand all folds (`zR`) if any closed, else collapse all (`zM`) | Yes |
| Mouse click on fold gutter icon | Normal (markdown) | Toggle fold on clicked line (`markdown_toggle_fold()`) | Yes |

### 6.3 NvimTree Buffer-Local Mappings (`nvim_tree_on_attach`)

| Key Combination | Mode | Action Performed | Active | Notes |
| --- | --- | --- | --- | --- |
| `h` | Normal | Collapse directory or jump to parent | Yes | — |
| `l` | Normal | Expand dir / step into open dir / preview file | Yes | — |
| `o` / `Enter` | Normal | Open file/directory | Yes | — |
| `Tab` | Normal | Preview file | Yes | — |
| `Ctrl + v` / `Ctrl + x` / `Ctrl + t` | Normal | Open in vertical split / horizontal split / new tab | Yes | **CONFLICT:** `Ctrl+v` intercepted by WezTerm Paste! |
| `a` | Normal | Create single file/directory | Yes | — |
| `A` | Normal | Open floating **Bulk Create** buffer (`:w` creates all listed paths/dirs) | Yes | Custom Lua implementation |
| `r` | Normal | Rename | Yes | — |
| `y` / `x` / `p` | Normal, Visual (`y`/`x`) | Copy / Cut / Paste node | Yes | — |
| `Y` / `X` | Normal | Clear NvimTree clipboard | Yes | — |
| `d` | Normal, Visual | Move to Trash (bulk if marks exist) | Yes | — |
| `D` | Normal, Visual | Permanent Delete (bulk if marks exist) | Yes | — |
| `.` | Normal | Toggle hidden dotfiles | Yes | — |
| `i` | Normal | Show file info popup | Yes | — |
| `cc` / `cd` / `cf` / `cn` / `cr` | Normal (`cc` also Visual) | Copy absolute path / directory / filename / basename (no ext) / relative path | Yes | Default `c` deleted |
| `f` | Normal | Live filter | Yes | — |
| `s` / `S` | Normal | `Snacks.picker.files` / `Snacks.picker.grep` in target directory | Yes | `S` needs `rg` |
| `z` / `Z` | Normal | Floating `fzf` search in dir / `zoxide` directory jump | Yes | Uses `fzf` and `zoxide` |
| `Space` | Normal, Visual | Toggle mark selection | Yes | — |
| `v` / `V` | Normal, Visual | Visual-line select range / deselect range of marks | Yes | — |
| `Ctrl + a` / `Ctrl + r` / `Esc` | Normal | Select all visible / Invert selection / Clear marks | Yes | — |
| `E` / `W` / `R` / `q` | Normal | Expand all / Collapse all / Refresh / Close explorer | Yes | — |
| `F1` | Normal | Toggle NvimTree help | Yes | **CONFLICT:** Intercepted globally by Hyprland `F1` (Mute) |

---

## 7. File Managers

### 7.1 Lucid Lumen (`~/.config/quickshell/lucidlumen/LumenWindow.qml` & `FolderPane.qml`)

Launched via `Super + E` and XDG FileChooser portal.

| Key Combination | Action Performed | Conflicts / Notes |
| --- | --- | --- |
| `Ctrl + T` / `Ctrl + W` / `Ctrl + Shift + T` | New tab / Close tab / Reopen closed tab | — |
| `Ctrl + Tab` / `Ctrl + PgDown` & `Ctrl + Shift + Tab` / `Ctrl + PgUp` | Next / Previous tab | — |
| `Ctrl + N` / `Ctrl + Q` | New window / Close window (or cancel portal chooser) | — |
| `Ctrl + L` / `Alt + D` | Edit address bar | — |
| `Ctrl + F` | Start path/search edit | — |
| `Ctrl + H` | Toggle hidden files | — |
| `Ctrl + 1` / `Ctrl + 2` | Grid view / List view | — |
| `Ctrl + =` / `Ctrl + +` / `Ctrl + -` / `Ctrl + 0` | Zoom in / Zoom out / Reset icon size (`80`) | — |
| `Ctrl + B` / `F9` | Toggle sidebar | `F9` works (Hyprland `F9` disabled) |
| `Alt + P` | Toggle preview pane | — |
| `Ctrl + D` / `Ctrl + K` | Toggle bookmark / Connect to server | — |
| `Ctrl + I` / `Alt + Return` | Properties dialog | — |
| `Alt + Left` / `Alt + Right` / `Alt + Up` / `Alt + Home` | Back / Forward / Go up / Home | — |
| `Backspace` | Go to parent folder | — |
| `F5` / `Ctrl + R` | Reload directory | **CONFLICT:** `F5` intercepted by Hyprland Brightness Down (`Ctrl+R` works) |
| `F2` | Rename selection | **CONFLICT:** `F2` intercepted by Hyprland Volume Down |
| `Delete` / `Shift + Delete` | Move to Trash / Permanent Delete | — |
| `Ctrl + A` / `Ctrl + C` / `Ctrl + X` / `Ctrl + V` / `Ctrl + Z` | Select all / Copy / Cut / Paste / Undo | — |
| `Ctrl + Shift + N` | New folder | — |
| `Menu` / `Shift + F10` | Context menu | — |
| `Arrows` / `Home` / `End` / `PgUp` / `PgDown` / `Enter` / `Esc` | Grid/list navigation, open, clear filter/selection | Typing printable char starts live type-ahead filter |

### 7.2 KDE Dolphin — Custom `"Windows Explorer"` Scheme (`~/.local/share/dolphin/shortcuts/Windows Explorer`)

Active in Dolphin (`~/.config/dolphinrc` -> `Current Scheme=Windows Explorer`). Default for `inode/directory`.

| Group | Key Combination | Action | Conflicts |
| --- | --- | --- | --- |
| **Windows / Tabs** | `Ctrl+N`, `Ctrl+T`, `Ctrl+W`, `Ctrl+Shift+T`, `Ctrl+Q` | New window, New tab, Close tab, Undo close tab, Quit | — |
| **Tab Switching** | `Alt+1..9`, `Alt+0`, `Ctrl+PgDown`/`Ctrl+]`/`Ctrl+Tab`, `Ctrl+PgUp`/`Ctrl+[`/`Ctrl+Shift+Tab` | Activate tab 1–9 / last / next / prev | — |
| **Navigation** | `Alt+Left`/`Backspace`, `Alt+Right`, `Alt+Up`, `Alt+Home`, `Ctrl+L`/`Alt+D`, `F6` | Back, Forward, Up, Home, Replace location, Editable location | `F6` intercepted by Hyprland Brightness Up |
| **Search / Filter / Refresh** | `Ctrl+F`, `Ctrl+Shift+F`, `Ctrl+I` or `/`, `F5` | Find, Search tool, Filter bar, Refresh | `F5` intercepted by Hyprland Brightness Down |
| **File Operations** | `Ctrl+C`/`Ctrl+Ins`, `Ctrl+X`, `Ctrl+V`/`Shift+Ins`, `Ctrl+Z`, `Ctrl+Shift+Z`/`Ctrl+Y`, `F2`, `Ctrl+Shift+N`, `Del`, `Shift+Del`, `Ctrl+D`, `Ctrl+Alt+C`, `Alt+Return` | Copy, Cut, Paste, Undo, Redo, Rename, New folder, Trash, Permanent delete, Duplicate, Copy location, Properties | `F2` intercepted by Hyprland Volume Down |
| **Selection** | `Ctrl+A`, `Ctrl+Shift+A`, `Space` | Select all, Invert selection, Toggle selection mode | — |
| **View & Panels** | `Ctrl+H`/`Alt+.`, `Ctrl+1/2/3/4`, `Ctrl++`/`=`/`-`/`0`, `F3`/`Ctrl+F3`/`Shift+F3`/`Ctrl+Shift+F3`, `Shift+F5`/`Shift+F6`, `Ctrl+S`, `F4`/`Ctrl+Shift+F4`/`Shift+F4`/`Alt+Shift+F4`, `F7`, `F8`/`F11`, `F9`, `Ctrl+P`, `F12`, `Ctrl+B`, `Ctrl+M`, `F10`, `Ctrl+Alt+I`, `Ctrl+Alt+,`, `Ctrl+Shift+,`, `F1`, `Shift+F1` | Hidden files, Icons/Compact/Details/Columns, Zoom, Split view ops, Terminal panel, Folders/Info/Places/Preview panels, Bookmarks, Menubar, Hamburger menu, Command bar, Config, Help | `F1`, `F3`, `F4`, `F8`, `F11` intercepted globally by Hyprland! |

---

## 8. Lucid Shell Built-In Overlays & Lens

### 8.1 Lucid Lens (Default Image/Video Viewer — `LensWindow.qml`)
- `Ctrl+W` / `Ctrl+Q`: Close
- `Ctrl+Z` / `Ctrl+Shift+Z` / `Ctrl+Y`: Undo / Redo
- `Ctrl+S` / `Ctrl+Shift+S`: Save / Save As
- `Ctrl+C` / `Ctrl+Shift+C` / `Ctrl+V` / `Ctrl+O`: Copy image / Copy path / Paste / Open
- `Ctrl++`/`=` / `Ctrl+-` / `Ctrl+0`: Zoom in / out / Fit
- `F11` (**CONFLICT** with Hyprland), `F5` (**CONFLICT** with Hyprland), `F2` (**CONFLICT** with Hyprland): Immersive / Slideshow / Rename
- `Ctrl+I` / `Alt+Return`: Toggle info panel
- `Left`/`Right`/`PgUp`/`PgDown`/`Space`/`Backspace`: Next/prev image, pan, or pause video/slideshow
- `Up`/`Down`: Pan vertically or volume ±5% for video
- `K` / `J` / `L`: Video play/pause and seek

### 8.2 Lucid Switcher (`Switcher.qml` — `Ctrl+Alt+Tab`)
- `Tab` / `Backtab` / `Left` / `Right` / `Up` / `Down` / `Home` / `End`: Navigate windows
- `Return` / `Enter` / `Space`: Focus selected window
- `Delete`: Close highlighted window
- `Escape`: Dismiss switcher

### 8.3 Lucid Session Screen (`Session.qml` — `Ctrl+Alt+Delete`)
- Single-key actions: `L` (Lock), `S` (Suspend/Sleep), `E` (Log out/Exit), `R` (Reboot), `P` (Power off)
- `Left` / `Right` / `Tab` / `Shift+Tab` / `Return` / `Space` / `Escape`: Navigate, confirm, or cancel

### 8.4 LucidShot (`ShotStage.qml` — `Print` / `Super+D`)
- `Escape`: Cancel capture; `Return` / `Enter` / `Space`: Confirm/capture; `Tab`: Switch capture mode
- `Arrows`: Nudge selection; `Delete` / `Backspace`: Remove annotation
- In `mark` (annotation) phase: `Ctrl+Z` (Undo), `Ctrl+Y` (Redo), `Ctrl+C` (Copy), `Ctrl+S` (Save)

---

## 9. Browser (Mozilla Firefox `162.0.2`)

No custom Firefox `userChrome.css` / `user.js` key remapping detected (profile internals excluded from audit). Standard Linux Firefox shortcuts apply, with the following **Compositor Interactions**:
- `Ctrl + Y` is bridged by `hypr-win-text.lua` to `Ctrl + Shift + Z` (Redo in text fields; note Firefox's native `Ctrl+Y` is rarely used on Linux except History sidebar on some platforms, where `Ctrl+H` is standard).
- `F3` (Find Next), `F5` (Reload), `F6` (Focus URL bar), and `F11` (Firefox Fullscreen) are intercepted by Hyprland global binds (`Ctrl+R`, `Ctrl+L`, `Ctrl+G` remain unaffected).

---

## 10. Inactive Legacy Shortcuts (`~/.config/hypr/win11/keybinds.lua`)

**Status: INACTIVE** — `~/.config/hypr/win11/` is NOT `require`d in `hyprland.lua`. Preserved on disk only as a prior Windows 11 Hyprland experiment (~56 bindings including `Alt+Tab` thumbnail switcher, `Super+Q` close, `Super+X` WinX menu, `Super+G` game bar, `Super+D` show desktop, `Super+Home` minimize others, `Super+,` Aero Peek, `Super+Ctrl+D` create virtual desktop, `Super+Ctrl+F4` close desktop, and `win11_move`/`win11_resize` submaps). None of these are bound in the live compositor.

---

## 11. Text Manipulation vs Window/OS Navigation Matrix

| Shortcut Family | Text Manipulation / App Domain | Window / OS Navigation Domain | Separation Mechanism |
| --- | --- | --- | --- |
| **`Ctrl + Letters/Arrows`** (`Ctrl+A/C/X/V/Z/F`, `Ctrl+Arrows`, `Ctrl+Backspace/Delete`, `Home/End`) | Handled natively by GUI apps, shells, and editors | **Never intercepted by Hyprland** (except context-gated `Ctrl+Y` and `Ctrl+Shift+Esc`) | Deliberate design rule in `hypr-win-text.lua` |
| **`Ctrl + Y`** | Terminal/Vim/Bash receive raw `Ctrl+Y` (yank / scroll-up / completion); LibreOffice receives native `Ctrl+Y` | Remapped to `Ctrl+Shift+Z` in GUI apps (Firefox, GTK, Qt) | Dynamic `redo_bind:set_enabled(false)` on `+terminal` windows & exclusive layers |
| **`Ctrl + C / Ctrl + V`** | Inside WezTerm: smart copy-if-selected / paste | Outside WezTerm: standard GUI copy/paste | Handled inside `wezterm.lua` (not compositor) |
| **`Super + *`** | Never used for text editing | Owns **all** WM focus (`H/J/K/L`), swap (`Ctrl+H/J/K/L`), snap (`Arrows`, `Z`), workspaces (`1..0`, `Ctrl+Arrows`, `Tab`), Lucid panels, and app launchers (`Return`, `E`) | Clean Super-modifier isolation |
| **`Alt + *`** | Standard app navigation (`Alt+Left/Right/Up` in Lumen/Dolphin/Firefox, `Alt+B/F` in Bash, `Alt+h/j/k/l` in Herdr) | Only `Alt+F4` (close), `Alt+Space` (window menu), `Alt+Tab`/`Alt+Shift+Tab` (workspaces), `Ctrl+Alt+Tab` (switcher), `Ctrl+Alt+Del` (session) are global | Minimal Alt footprint at compositor level |
| **`Ctrl + Space`** | Unused in GUI text | Multiplexer prefix in **both** `tmux` and `herdr` | Application-level inside terminal |

---

## 12. Conflict & Inconsistency Analysis

| Severity | Key Combination | Conflicting Components | Effective Live Behavior |
| --- | --- | --- | --- |
| **High** | `Super + V` | Hyprland `keybinds.json` (Clipboard history) **vs** WezTerm (`PasteFrom("Clipboard")`, changed from `Ctrl+V`) | **Hyprland wins globally.** Until the user chooses whether to rebind or remove Hyprland's `SUPER+V`, pressing `Super+V` opens Lucid Clipboard history instead of pasting in WezTerm (`Ctrl+Shift+V` remains available). |
| **High** | `F1`, `F2`, `F3`, `F4`, `F5`, `F6`, `F8` | Hyprland `keybinds.json` (Audio/Brightness/RFKill) **vs** Dolphin, Lumen, Lens, Firefox, Neovim | **Hyprland wins globally** (left unchanged per user instruction). |
| **Medium** | `F11` | Hyprland `keybinds.json` (Fullscreen) **vs** Firefox Fullscreen, Lucid Lens Immersive (`F11`), Dolphin Info Panel (`F11`) | **Hyprland wins globally** (left unchanged per user instruction). |
| **Low** | `Ctrl + Space` | Former `tmux` vs `herdr` conflict **resolved** (`tmux` removed; `herdr` owns `Ctrl+Space`). | Resolved. |
| **Low** | `Alt + Tab` | Hyprland `keybinds.json` (Workspace `+1`) **vs** muscle memory for window switching | Switches workspaces; window switching is on `Ctrl+Alt+Tab`. |
| **Low** | `Super + L` | Hyprland `keybinds.json` (Focus Right) **vs** Windows/Linux Lock Screen convention | Focuses right window; lock is via `Ctrl+Alt+Delete` -> `L` (`F10` lock is disabled). |
| **Low** | `Super + D` | Duplicate of `Print` (both call `qs ipc call snap toggle`) | Intentional or leftover; both trigger region screenshot. |
| **Low** | `Alt + Shift` | XKB `grp:alt_shift_toggle` with only single `us` layout | No-op currently, but XKB consumes bare `Alt+Shift` press-release events. |
