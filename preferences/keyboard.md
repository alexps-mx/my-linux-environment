# Keyboard Preferences & Ergonomics

Observed preferences extracted directly from `~/.config/hypr/`, `~/.config/lucid/keybinds.json`, `~/.config/wezterm/wezterm.lua`, `~/.tmux.conf`, `~/.config/herdr/config.toml`, `~/.config/nvim/init.lua`, and Dolphin's `Windows Explorer` shortcut scheme.

---

## 1. Layout & Input Settings

- **Keyboard Layout:** `us` (English US), no variant, no custom model (`~/.config/hypr/modules/input.lua`).
- **Layout Toggle Option:** `grp:alt_shift_toggle` (configured in XKB options, currently 1 layout active).
- **NumLock:** Enabled on main keyboard (`at-translated-set-2-keyboard`).
- **Pointer Finder:** Tapping `Ctrl_L` or `Ctrl_R` alone within `400 ms` magnifies the cursor 4× for `1000 ms` (`modules/plugins.lua`).

---

## 2. Modifier Philosophy

This environment follows a clear **hybrid Windows + Vim ergonomics** design:

1. **`Super` (Meta) = Operating System & Window Manager**:
   - Tap `Super` alone -> Application launcher (Windows Start key feel).
   - `Super + Arrows` -> Aero-style half snapping (`Left`/`Right`) and two-step maximize/restore (`Up`/`Down`).
   - `Super + Z` -> Windows 11-style Snap Layouts & Hyprland layout switcher (`snap-layouts.py`).
   - `Super + H / J / K / L` -> Vim directional window focus; `Super + Ctrl + H / J / K / L` -> Swap windows.
   - `Super + 1..0` / `Super + Shift + 1..0` -> Switch / move across workspaces 1–10.
   - `Super + Ctrl + Left / Right` -> Previous / next existing workspace (Windows Virtual Desktop parity).
   - `Super + Return` -> Terminal; `Super + E` -> File manager; `Super + Shift + V` -> Clipboard history (`Super + V` reserved for WezTerm Paste); `Super + .` -> Emoji picker; `Super + I` -> Settings; `Super + A` -> Quick Settings; `Super + N` -> Notifications; `Super + Tab` -> Workspace overview.
2. **`Alt` = Window Chrome, Session & App History**:
   - `Alt + F4` -> Close window (or dismiss exclusive Lucid overlay).
   - `Alt + Space` -> Windows-style Window System Menu (`R/M/S/N/X/C` + Move/Size submaps).
   - `Alt + Tab` / `Alt + Shift + Tab` -> Step workspaces (`+1` / `-1`), while `Ctrl + Alt + Tab` opens the cross-workspace visual window switcher.
   - `Ctrl + Alt + Delete` -> Lucid Session screen (`L/S/E/R/P`).
   - `Alt + Left / Right / Up / Home` -> Preserved for file managers (Lumen, Dolphin) and browser back/forward.
   - `Alt + h / j / k / l` -> Pane focus inside Herdr.
3. **`Ctrl` = Text Manipulation & In-App Commands**:
   - Left untouched by Hyprland except for context-aware `Ctrl+Y` (Redo, auto-disabled in terminals/LibreOffice) and `Ctrl+Shift+Esc` (Windows Task Manager -> `special:sysmon` `htop`).
   - Inside WezTerm: smart `Ctrl+C` (copy if selected, else SIGINT) and `Super+V` (paste, changed from `Ctrl+V` on 2026-12-28).
4. **`Ctrl + Space` = Terminal Multiplexer Prefix**:
   - Used exclusively by **Herdr** (former `tmux` conflict resolved with `tmux` removal).
5. **Vim Muscle Memory Everywhere Inside the Terminal**:
   - `h/j/k/l` navigation in Hyprland (`Super+hjkl`), `herdr` (`Alt+hjkl`), and Neovim (`Ctrl+hjkl` splits, `jj` -> `<Esc>`, custom NvimTree navigation).

---

## 3. Known Ergonomic Tradeoffs to Revisit Later

- Bare `F1`–`F6` and `F8` are globally bound to volume/brightness/rfkill in `keybinds.json`, shadowing application keys (`F1` help, `F2` rename, `F5` refresh) even though `XF86*` media keys are also bound.
- `F11` is bound globally to Hyprland fullscreen, shadowing app-level `F11` handlers.
- WezTerm `Super+V` Paste and Hyprland `Super+Shift+V` Clipboard history no longer conflict (verified live).
- See [`../audit/shortcuts.md`](../audit/shortcuts.md) for the complete inventory and conflict table.
