# Unresolved Items, Unknowns & Audit Limitations

Every item that could not be inspected, verified, or determined with 100% certainty during this read-only audit is documented transparently below.

---

## 1. System & Hardware Unknowns

| Item | Status | Explanation / Preventing Factor |
| --- | --- | --- |
| **Bootloader & Boot Entries (`/boot`)** | `UNKNOWN` | `/boot` (`/dev/vda1`, `vfat`) is mounted with `fmask=0177,dmask=0077` (root-only). Read-only user access returned `Permission denied`. `efibootmgr` is installed, suggesting UEFI (`systemd-boot` or `GRUB`), but exact bootloader, timeout, and entry files could not be inspected without root privileges. |
| **OpenGL / Vulkan Driver Capabilities (`glxinfo`, `vulkaninfo`)** | `PARTIALLY VERIFIED` | `mesa-utils` (`glxinfo`) and `vulkan-tools` (`vulkaninfo`) are not installed (cannot install packages in read-only audit). DRM/GL 3.2 / explicit sync / FP16 support was verified via `hyprctl systeminfo` instead. |
| **Bare-Metal Target Hardware** | `UNKNOWN` | The audited environment currently runs inside a **KVM/QEMU virtual machine** (Virtio GPU, Virtio NIC, SPICE guest agent, 1280×800 QEMU Monitor, no Wi-Fi/Bluetooth hardware, no physical touchpad). Future reproduction on bare-metal hardware will require reviewing GPU drivers, monitor scaling/refresh, touchpad sensitivity, backlight (`brightnessctl`), and Bluetooth/Wi-Fi services. |
| **Keyboard Physical Layout / Hardware Media Keys** | `UNKNOWN` | Hyprland reports `at-translated-set-2-keyboard` with `us` layout and `grp:alt_shift_toggle` (single layout configured). Whether the user's physical host keyboard has dedicated `XF86*` media keys vs relying on bare `F1`–`F6`/`F8` function keys is not verifiable from inside the VM. |

---

## 2. Application & Configuration Unknowns

| Item | Status | Explanation / Preventing Factor |
| --- | --- | --- |
| **Firefox Extensions, Custom Shortcuts & `about:config` Tweaks** | `UNKNOWN` | `~/.config/mozilla/firefox/profiles.ini` exists, and no `userChrome.css` / `userContent.css` / `user.js` was found under `~/.config/mozilla/`. Live Firefox profile contents (`prefs.js`, `extensions.json`, `logins.json`, `cookies.sqlite`) were intentionally not read or copied to avoid exposing personal session data/credentials. |
| **Neovim Runtime Effective Keymaps** | `PARTIALLY VERIFIED` | All user-defined keymaps in `~/.config/nvim/init.lua` were audited completely. Plugin default keymaps (from `snacks.nvim` picker, `nvim-tree.lua` defaults, `dashboard-nvim`, `yazi.nvim`) were not dumped by launching Neovim interactively, to avoid creating/mutating Neovim state files. |
| **Herdr Full Built-In Default Keymap** | `PARTIALLY VERIFIED` | Custom `[keys]` overrides in `~/.config/herdr/config.toml` (`prefix = "ctrl+space"`, `alt+h/j/k/l`, `prefix+y`) were audited directly. Built-in default keybindings inside the compiled `herdr 0.9.5` binary were not exhaustively enumerated. |
| **Yazi Configuration** | `DEFAULT` | No `~/.config/yazi/` directory exists; Yazi runs with Arch Linux package defaults (`yazi 26.9.1-2`). |
| **htop Configuration** | `DEFAULT` | `~/.config/htop/` exists as an empty directory; `htop 3.5.3-1` uses defaults. |
| **Lucid Shell `keybinds.json` Exit Command** | `UNVERIFIED AT RUNTIME` | `SUPER + M` executes `command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'`. `hyprshutdown` is not installed, and the fallback could not be tested without exiting the live Hyprland session. |
| **Active `spice-wl-sync` Usage** | `UNCLEAR` | `~/.local/bin/spice-wl-sync` exists and bridges X11 (`xclip`) and Wayland (`wl-paste`/`wl-copy`) clipboards for SPICE, but it was not running in `ps` and is not referenced in `modules/autostart.lua`, `lucid-startup.lua`, or systemd user units. |
| **Inactive `~/.config/hypr/win11/` Purpose** | `INACTIVE / LEGACY` | A full Win11-style Hyprland Lua + Python + compiled C UI (`win11-ui`) exists in `~/.config/hypr/win11/` but is not `require`d anywhere in `hyprland.lua`. Whether it should be archived or deleted is a user decision for a future phase. |

---

## 3. Visual & Screenshot Limitations

| Item | Status | Explanation |
| --- | --- | --- |
| **Reference Screenshots Captured** | `PARTIAL (2 captured)` | Captured [`visual/reference-screenshots/desktop-full.png`](../visual/reference-screenshots/desktop-full.png) (`1280x800`, showing the complete desktop, Lucid top bar, Progress & System widgets, cursor, and Lucid Launcher in Wallpaper Picker mode) and cropped [`visual/reference-screenshots/top-bar.png`](../visual/reference-screenshots/top-bar.png) (`1280x65`). |
| **Additional Interactive Screenshots (Terminal, File Manager, Neovim, Multi-Window Arrangement)** | `NOT CAPTURED` | Capturing those states would have required switching workspaces, closing the active wallpaper picker, or launching/focusing applications, which was avoided to keep the audit strictly non-intrusive against the live user desktop. |
| **Wallpaper Changed Mid-Audit** | `OBSERVED` | Because the user browsed the Lucid wallpaper picker during the read-only audit, the active wallpaper changed from `pixel005.png` (initial inspection, `18:40`) -> `see001.jpg` (visible in `desktop-full.png`, `18:43`) -> `shadow001.png` (`18:44`). Both `pixel005.png` and `shadow001.png` are preserved losslessly in `visual/assets/wallpapers/`; all three reside in `~/Pictures/wallpapers/high-contrast-blue/` and use the same static `high-contrast-wb` dark palette (so system colors did not change). |
| **Lucid Shell Calculated Runtime Colors vs Raw Palette** | `VERIFIED VIA SDDM SYNC` | Lucid's `Theme.qml` derives several colors dynamically (e.g., `bg` with `blurAmount=0.5`, `fgAccent`, `accentContainer`, `success`, `warning`). Exact computed values were verified from `/usr/share/sddm/themes/lucid/users/alexps-mx/theme.conf` (written directly by `sync-sddm.sh` from the running Quickshell instance). |

---

## 4. Pending Actions & New Tradeoffs (2026-12-28)

| Item | Status | Details |
| --- | --- | --- |
| **Package removal (`kitty`, `kitty-terminfo`, `kitty-shell-integration`, `tmux`)** | `PENDING USER SUDO` | `sudo -n true` requires a password. Run: `sudo pacman -R kitty kitty-terminfo kitty-shell-integration tmux` |
| **WezTerm `Super+V` vs Hyprland global `SUPER+V`** | `CONFLICT (INTENTIONAL)` | Per user instructions, WezTerm paste changed from `Ctrl+V` to `Super+V` and Hyprland global binds were NOT modified. Hyprland's `SUPER+V` (Clipboard history) intercepts `Super+V` until user decides how to resolve. |
| **KDE native file dialog portal (`xdg-desktop-portal-kde`)** | `OPTIONAL` | `hyprland-portals.conf` sets `FileChooser=kde;gtk;gnome` and `lucid.portal` was removed, so Lumen is no longer used. Because `xdg-desktop-portal-kde` is not installed (and depends on `plasma-workspace`), file dialogs fall back to `xdg-desktop-portal-gtk` until/unless the user installs it. |
| **Session reload for live changes** | `PENDING USER APPROVAL` | Reload Hyprland (`hyprctl reload`) and restart Lucid Shell (or log out/in) so `Super+E -> dolphin`, `pinned.json`, `Dock.qml`, `Specials.qml`, and `xdg-desktop-portal` changes take effect in the running session. |
