# Collected Keyboard Shortcut Configuration Files

This directory collects centralized copies of the primary shortcut definition files from the audited environment. For the complete cross-environment shortcut inventory (including terminal, shell, tmux, Herdr, Neovim, Lumen, Lens, and conflict analysis), see [`../../audit/shortcuts.md`](../../audit/shortcuts.md).

| File in Repository | Original System Path | Component | Status |
| --- | --- | --- | --- |
| [`lucid-keybinds.json`](lucid-keybinds.json) | `~/.config/lucid/keybinds.json` | Hyprland + Lucid Shell global keybinds (94 active binds, 3 disabled) | Active |
| [`hypr-win-text.lua`](hypr-win-text.lua) | `~/.config/hypr/hypr-win-text.lua` | Global Windows-style `Ctrl+Y -> Ctrl+Shift+Z` redo bridge (auto-disabled in terminals & exclusive layers) | Active |
| [`dolphin-windows-explorer.xml`](dolphin-windows-explorer.xml) | `~/.local/share/dolphin/shortcuts/Windows Explorer` | KDE Dolphin custom "Windows Explorer" shortcut scheme (74 action bindings) | Active (when Dolphin is used) |

Additional files containing shortcuts are preserved in their respective component directories:
- Hyprland Move/Size submaps & snapping logic: [`../hyprland/hypr-user.lua`](../hyprland/hypr-user.lua)
- Dynamic cursor tap-Ctrl finder: [`../hyprland/modules/plugins.lua`](../hyprland/modules/plugins.lua)
- Alt+Space Window Menu & Super+Z Snap Layouts: [`../hyprland/user-scripts/win-menu.py`](../hyprland/user-scripts/win-menu.py), [`../hyprland/user-scripts/snap-layouts.py`](../hyprland/user-scripts/snap-layouts.py)
- WezTerm keys & mouse bindings (`Super+V` paste): [`../terminal/wezterm/wezterm.lua`](../terminal/wezterm/wezterm.lua)
- Herdr keybindings (unchanged, `Ctrl+Space` prefix): [`../terminal/herdr/config.toml`](../terminal/herdr/config.toml)
- Neovim keybindings: [`../neovim/init.lua`](../neovim/init.lua)
- Readline keybindings: [`../shell/inputrc`](../shell/inputrc)
- Former `tmux` config backup: [`../../backups/2026-12-28/home/.tmux.conf`](../../backups/2026-12-28/home/.tmux.conf)
