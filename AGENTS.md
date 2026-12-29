# AGENTS.md — Repository State & Operating Rules

## 1. Current Repository State

**Status:** Finalized & Verified Environment Snapshot (2026-12-28 on Arch Linux `7.3.11-arch1-2`, Hyprland `0.57.2`, Lucid Shell `1.21.2`).

This repository documents and preserves the active Arch Linux + Hyprland + Lucid Shell environment. Pre-change originals from the initial read-only audit are preserved in [`backups/2026-12-28/`](backups/2026-12-28/) with a manifest (`MANIFEST.md`).

### Changes Applied on 2026-12-28
1. **Dolphin as sole file manager:** `Super+E` launches `dolphin`; Dock pins `org.kde.dolphin`; `inode/directory` defaults to `org.kde.dolphin.desktop`; `hyprland-portals.conf` removes `lucid` (`FileChooser=kde;gtk;gnome`) and `~/.local/share/xdg-desktop-portal/portals/lucid.portal` was removed (backed up). Lumen itself was NOT deleted.
2. **WezTerm independent of Kitty:** WezTerm now reads/watches its own `~/.config/wezterm/lucid-colors.conf` and `~/.config/wezterm/lucid-glass.conf`, uses system `JetBrainsMono Nerd Font Mono` (no `/usr/lib/kitty/fonts`), Matugen writes `[templates.wezterm]`, `apply-theme.sh` writes WezTerm's palette, and `Dock.qml`, `Specials.qml`, `lucid-specials.lua`, `modules/binds.lua`, and `pinned.json` prefer WezTerm.
3. **WezTerm paste shortcut & clipboard rebind:** Changed `Ctrl+V` -> `Super+V` for Paste in `wezterm.lua`, and reassigned Lucid Shell clipboard history from `SUPER + V` to `SUPER + SHIFT + V` in `~/.config/lucid/keybinds.json` (backup in [`backups/2026-12-28-super-v/`](backups/2026-12-28-super-v/)).
4. **tmux & Kitty removed:** Packages `kitty`, `kitty-terminfo`, `kitty-shell-integration`, and `tmux` are uninstalled (verified via `pacman -Q`). `~/.tmux.conf` was removed (backed up) and removed from active `config/`. **Herdr** (`Ctrl+Space` prefix) was left completely untouched.
5. **ripgrep verified for Neovim:** `ripgrep 16.0.0-1` is already installed (`/usr/bin/rg`, dependency of `ripgrep-all`), and Neovim + `Snacks.picker.grep` detect it (`rg=1`).
6. **Hyprland `F1`–`F6` and `F11`:** Intentionally left unchanged (verified live via `hyprctl binds -j`).

### Optional Remaining Cleanup / Decisions
- Leftover inactive directory `~/.config/kitty/` remains on disk (not referenced by WezTerm or any active config; backed up in `backups/2026-12-28/config/kitty/`).
- Restart Lucid Shell (or log out/in) if not yet restarted so `pinned.json`, `Dock.qml`, `Specials.qml`, and `xdg-desktop-portal` changes are all active in the running session (Hyprland `SUPER + SHIFT + V` / `SUPER + E` binds are already live).

## 2. Operating Rules

1. **Always back up before editing:** Store dated pre-change copies under `backups/<YYYY-MM-DD>/` before modifying any live configuration file.
2. **Never commit or copy secrets:** Exclude passwords, API keys, OAuth/GitHub tokens (`~/.config/gh/`), private SSH/GPG keys (`~/.gnupg/`), browser profiles/cookies/credentials (`~/.config/mozilla/`), shell history (`~/.bash_history`), and personal session/log files.
3. **Accuracy over speculation:** Distinguish verified runtime state from pending actions requiring user approval or `sudo`.
4. **Only apply explicitly authorized changes:** Do not redesign, optimize, or touch unrelated components (especially Herdr, Neovim plugins/keys, Dolphin shortcuts, or Hyprland `F1`–`F6`/`F11`).
5. **Do not push to remote** unless explicitly authorized by the user.
6. **Language convention:** Keep repository documentation in **English** while preserving original Spanish comments inside copied user configuration files.
