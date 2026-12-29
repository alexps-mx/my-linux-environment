# Visual Effects, Blur, Opacity, Animations & Cursor Physics

All parameters below are extracted directly from `~/.config/hypr/modules/{decorations,animations,layerrules,plugins}.lua`, `lucid-glass.lua`, `lucid-settings.lua`, `lucid-specials.lua`, `prefs.json`, `Theme.qml`, and `lucidbar/blur.json`.

---

## 1. Blur, Shadows & Compositor Transparency

| Effect | Setting | Active Value | Source |
| --- | --- | --- | --- |
| **Hyprland Blur** | `decoration.blur.enabled` | `true` | `modules/decorations.lua`, verified via `hyprctl` |
| **Hyprland Blur Kernel** | `size` / `passes` / `vibrancy` / `noise` / `ignore_opacity` | `9` / `3` / `0` / `0` / `true` | `modules/decorations.lua` |
| **Hyprland Blur X-Ray** | `layer_rule` `quickshell` `xray` | **Disabled** (commented out intentionally so glass frosts windows behind panels) | `modules/layerrules.lua` |
| **Special Workspace Blur / Dim** | `decoration.blur.special` / `decoration.dim_special` | `false` / `0.20` | `lucid-specials.lua` |
| **Window Drop Shadows** | `decoration.shadow.enabled` | **`false`** (configured fallback: `range=20`, `render_power=3`, `color=rgba(00000099)`) | `modules/decorations.lua`, verified via `hyprctl` |
| **Global Window Opacity** | `active_opacity` / `inactive_opacity` | `1.0` / `1.0` | `modules/decorations.lua`, verified via `hyprctl` |
| **Lucid Shell Glass Blur** | `lucidbar/blur.json` `value` | `0.5` -> panel alpha `1 - 0.5*0.85 = 0.575` | `lucidbar/blur.json`, `Theme.qml` |
| **Layer Rules** | `logout_dialog` (`blur=true`), `rofi` (`dim_around=true`, `animation=popin`), `lucid-pointer` (`no_anim=true`) | Active | `modules/layerrules.lua` |
| **Lock Screen Effects** | `lockBlur = 50`, `lockDim = 40`, `lockTint = true`, `lockDive = true` | Active (client-side blur) | `prefs.json`, `user-lock.conf` |
| **Screen Tearing** | `general.allow_tearing` | `false` | `modules/decorations.lua` |

---

## 2. Per-Application Opacity ("Glass") Rules

| Application | Opacity | Mechanism / Source |
| --- | --- | --- |
| **WezTerm** | `0.40` (`text_background_opacity = 1.0`) | Reads independent `~/.config/wezterm/lucid-glass.conf` (`background_opacity 0.40`) live |
| **Kitty** | `0.40` (`dynamic_background_opacity yes`) | `~/.config/kitty/lucid-glass.conf` (`prefs.json` `glassValues: kitty=0.4`) |
| **VSCodium** (`codium`, `vscodium`) | `0.90` | `~/.config/hypr/lucid-glass.lua` (`modules/glass.lua`) |
| **Firefox** (`firefox`) | `0.88` | `~/.config/hypr/lucid-glass.lua` |
| **Dolphin** (`org.kde.dolphin`, `dolphin`) | `0.88` | `~/.config/hypr/lucid-glass.lua` |
| **GNOME Calculator** (`org.gnome.calculator`, `gnome-calculator`) | `0.88` | `~/.config/hypr/lucid-glass.lua` |
| **Neovim / Herdr (inside WezTerm)** | Fully transparent backgrounds (`bg="none"` / `"reset"`) | Inherit WezTerm `0.40` frosted glass + Hyprland blur |

---

## 3. Window Decorations

- **Client-side / Server-side Titlebars:**
  - WezTerm: `window_decorations = "NONE"`, scrollbar disabled, tab bar hidden if 1 tab (`tab_bar_at_bottom = true`, non-fancy).
  - Hyprland draws uniform `2 px` borders (`#ffffff` active, `#3d3d3d` inactive) with `16 px` squircle corners (`rounding_power = 3`).
  - Xwayland untitled menus / Spotify popups: `no_blur`, `no_shadow`, `rounding = 0`, `decorate = false` (`modules/windowrules.lua`).
- **Cursor Styles:**
  - WezTerm: `SteadyBlock` (hollow when unfocused).
  - Kitty: `block` (`hollow` unfocused) with cursor trail (`cursor_trail 1`, `decay 0.15 0.8`).

---

## 4. Hyprland Animations (`~/.config/hypr/modules/animations.lua`)

`animations.enabled = true`

### Bezier Curves
- `easeOutQuint`: `(0.23, 1.00, 0.32, 1.00)`
- `easeOutCubic`: `(0.33, 1.00, 0.68, 1.00)`
- `easeInOutCubic`: `(0.65, 0.05, 0.36, 1.00)`
- `linear`: `(0.00, 0.00, 1.00, 1.00)`
- `almostLinear`: `(0.50, 0.50, 0.75, 1.00)`
- `quick`: `(0.15, 0.00, 0.10, 1.00)`
- `specialPop`: `(0.05, 0.70, 0.10, 1.00)`

### Active Animation Leaves
| Leaf | Speed | Curve | Style |
| --- | ---: | --- | --- |
| `global` | `10` | `default` | — |
| `workspaces` / `workspacesIn` / `workspacesOut` | `2.5` | `almostLinear` | `slide` |
| `specialWorkspace` | `4` | `specialPop` | `slidefadevert 15%` |
| `border` | `5.39` | `easeOutQuint` | — |
| `windows` | `6` | `easeOutQuint` | — |
| `windowsIn` | `3.5` | `easeOutCubic` | `popin 87%` |
| `windowsOut` | `20.5` | `easeOutQuint` | `slide bottom` |
| `fadeIn` / `fadeOut` / `fade` | `1.73` / `1.46` / `3.03` | `almostLinear` / `almostLinear` / `quick` | — |
| `layers` / `layersIn` / `layersOut` | `3.81` / `4` / `1.5` | `easeOutQuint` / `easeOutQuint` / `linear` | — / `fade` / `fade` |
| `fadeLayersIn` / `fadeLayersOut` | `1.79` / `1.39` | `almostLinear` | — |
| `zoomFactor` | `7` | `quick` | — |

---

## 5. Lucid Shell Motion & Dynamic Cursor Physics

- **Lucid Shell Motion (`prefs.json` & `Theme.qml`):**
  - `motionScale = 1.0 * 1.125 = 1.125`; `barMotionScale = 1.125 * 1.35 = 1.51875`.
  - `jellyMotion = true`, `jellyAmount = 1` (expressive overshoot wobble via `curveFastSpatial [0.42, 1.67, 0.21, 0.9]`).
  - Palette crossfade: `recolourMs = 1000 ms` (matches wallpaper fade duration).
- **`dynamic-cursors` Plugin (`modules/plugins.lua` + `lucid-settings.lua`):**
  - Mode: selective `tilt` on arrow, busy, help, and pointing-hand cursor shapes + `clientside`; text/resize/move/crosshair stay upright.
  - Tilt physics: `limit = 4500` px/s (overridden from `5000`), `activation = "negative_quadratic"`, `window = 100 ms`, `full = 180°`, `threshold = 1°`.
  - Pointer finder: Tap `Ctrl` (≤400 ms) magnifies pointer `4.0×` for `1000 ms` (`shake.threshold = 100000.0` disables shake-trigger, keeping tap-Ctrl magnify only; `ipc = true`, `hyprcursor.enabled = true`).
