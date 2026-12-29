# Text Navigation, Editing & Clipboard Preferences

Observed behavior across Hyprland, WezTerm, Bash/Readline, Fish, tmux, and Neovim.

---

## 1. Strict Separation: GUI Text vs Terminal Text

The environment explicitly separates **GUI text editing** (Windows-compatible `Ctrl`-based shortcuts) from **terminal/shell/modal text editing** (POSIX/Readline/Vim signals):

- **All standard Linux/Windows `Ctrl` text shortcuts are left untouched by the compositor** (`Ctrl+A/C/X/V/Z/F`, `Ctrl+Left/Right`, `Ctrl+Shift+Left/Right`, `Home`/`End`, `Ctrl+Home`/`End`, `Ctrl+Backspace`/`Delete`).
- **Global `Ctrl+Y` Redo Bridge (`~/.config/hypr/hypr-win-text.lua`):**
  - Bridges Windows `Ctrl+Y` (Redo) -> Linux `Ctrl+Shift+Z` in GUI applications (Firefox, GTK, Qt).
  - **Terminal protection is enforced at three levels:**
    1. Hyprland native window rule tags terminal/TUI/GUI-Vim classes (`org.wezfurlong.wezterm`, `kitty`, `lucid.htop`, `alacritty`, `foot`, `ghostty`, `konsole`, `neovide`, `emacs`, etc.) with `+terminal`.
    2. Dynamic `M.redo_bind:set_enabled(false)` on focus/workspace/layer events so Hyprland does not even intercept `Ctrl+Y` when a terminal, LibreOffice/OnlyOffice/WPS window, or exclusive layer is focused.
    3. Runtime guard inside the `on_ctrl_y` callback before calling `hl.dsp.send_shortcut`.

---

## 2. Terminal Text & Clipboard Ergonomics (`WezTerm`)

Configured in `~/.config/wezterm/wezterm.lua`:
- **Smart `Ctrl + C`:** Copies selection to both `Clipboard` and `PrimarySelection` and clears selection if text is highlighted; otherwise passes standard `Ctrl+C` (`SIGINT`) to the running process.
- **`Super + V`:** Pastes from `Clipboard` *(changed from `Ctrl+V` on 2026-12-28 so raw `Ctrl+V` reaches terminal apps such as Neovim Visual Block mode `<C-v>`)*; Hyprland clipboard history moved to `Super + Shift + V` (verified live).
- **Copy-on-Select:** Releasing Left Mouse Button (single, double, or triple click; plain, `Shift`, or `Alt`) automatically copies the selection to `ClipboardAndPrimarySelection` (single click without drag opens links).
- **Smooth Wayland Scroll:** Mouse wheel scrolls `2` lines per step (`scroll_lines = 2`) in both normal and alternate buffers.

---

## 3. Shell Line Editing (`Bash` + `Readline`, `Fish`)

- **Bash (`/etc/inputrc`):** Standard Emacs line editing (`Ctrl+A/E`, `Ctrl+W`, `Ctrl+U/K`, `Ctrl+R`, `Ctrl+Y` yank, `Ctrl+Left/Right` & `Alt+Left/Right` word jumping, `Home`/`End`, `Delete`).
- **Fish:** Default Fish interactive editing with autosuggestions (`Right`/`Ctrl+F`) and no startup greeting.

---

## 4. Multiplexer Copy Mode (`tmux`)

Configured in `~/.tmux.conf`:
- `setw -g mode-keys vi`
- `Prefix + [` enters copy mode; `Prefix + ]` pastes; `Prefix + =` chooses buffer; `Prefix + _` deletes latest buffer.
- `v` begins selection (Vim visual mode), `y` copies and exits (`copy-pipe-and-cancel`), `Escape` clears active selection first and exits copy mode on second press.

---

## 5. Neovim Editing Preferences (`~/.config/nvim/init.lua`)

- `jj` in Insert mode -> `<Esc>` (home-row escape).
- `Ctrl + [` in Terminal mode -> `<C-\><C-n>`.
- `Ctrl + h/j/k/l` in Normal mode -> move between Neovim windows.
- `<Space>l` -> clear search highlighting (`:nohlsearch`), `diffupdate`, and redraw.
- **Custom Markdown Workflow:**
  - Heading-based folding (`markdown_foldexpr`) with fenced code-block awareness (` ``` ` / `~~~`).
  - `Tab` toggles current heading fold (`za`); `Shift+Tab` toggles all folds (`zR`/`zM`); clickable fold chevrons (`` / ``) in custom `statuscolumn`.
  - Rendered inline via `render-markdown.nvim` (custom heading icons, checkboxes, links).
- **Auto-closing auxiliary windows:** Automatically closes `NvimTree` when quitting the last real buffer window (`QuitPre` / `WinEnter` autocmds).

---

## 6. System Clipboard Stack

- **Wayland Clipboard:** `wl-clipboard` (`wl-copy`/`wl-paste`) + `cliphist` history daemon managed by Quickshell (`wl-paste --type text/image --watch cliphist store`).
- **Clipboard History UI:** `Super + Shift + V` opens Lucid Launcher in clipboard mode *(moved from `Super + V` on 2026-12-28)*.
- **GTK Middle-Click Paste:** Disabled (`org.gnome.desktop.interface gtk-enable-primary-paste = false`).
- **VM Clipboard Bridge:** `spice-vdagent` active; `~/.local/bin/spice-wl-sync` script also present for X11<->Wayland sync.
