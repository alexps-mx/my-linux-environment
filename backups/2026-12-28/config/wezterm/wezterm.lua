-- WezTerm — configuración transpuesta desde Kitty + Lucid.
-- Lee dinámicamente la paleta (matugen-colors.conf) y la opacidad Glass
-- (lucid-glass.conf) que genera Lucid, y recarga en vivo cuando cambian.

local wezterm = require("wezterm")
local config = wezterm.config_builder()

local home = wezterm.home_dir
local kitty_colors_path = home .. "/.config/kitty/matugen-colors.conf"
local kitty_glass_path = home .. "/.config/kitty/lucid-glass.conf"

-- Recarga automática cuando Lucid actualiza tema, wallpaper o el slider Glass
config.automatically_reload_config = true
wezterm.add_to_config_reload_watch_list(kitty_colors_path)
wezterm.add_to_config_reload_watch_list(kitty_glass_path)

-- Parsea archivos key/value simples estilo kitty.conf
local function parse_kitty_kv(path)
  local map = {}
  local f = io.open(path, "r")
  if not f then
    return map
  end
  for line in f:lines() do
    local trimmed = line:match("^%s*(.-)%s*$")
    if trimmed ~= "" and not trimmed:match("^#") then
      local key, val = trimmed:match("^(%S+)%s+(.+)$")
      if key and val then
        map[key] = val
      end
    end
  end
  f:close()
  return map
end

local kc = parse_kitty_kv(kitty_colors_path)
local kg = parse_kitty_kv(kitty_glass_path)

local function col(key, fallback)
  return kc[key] or fallback
end

-- Tipografía (JetBrains Mono 10pt + la fuente privada de símbolos Nerd Font que trae Kitty + emojis)
config.font_dirs = { "/usr/lib/kitty/fonts" }
config.font = wezterm.font_with_fallback({
  "JetBrains Mono",
  "Symbols Nerd Font Mono",
  "Noto Color Emoji",
  "Adwaita Mono",
  "Noto Sans Mono",
})
config.font_size = 10.0

-- Margen interno idéntico a window_padding_width = 25 en Kitty
config.window_padding = {
  left = 25,
  right = 25,
  top = 25,
  bottom = 25,
}

-- Estética de ventana minimalista sin barra de título ni scrollbar (Hyprland pone bordes, rounding y blur)
config.window_decorations = "NONE"
config.enable_scroll_bar = false
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true

-- Opacidad dinámica (sigue Settings > General > Glass; el efecto frost/blur lo aplica Hyprland)
local glass_opacity = tonumber(kg["background_opacity"])
config.window_background_opacity = glass_opacity or 0.50
config.text_background_opacity = 1.0

-- Cursor en bloque (WezTerm lo dibuja hueco automáticamente al perder foco, igual que Kitty)
config.default_cursor_style = "SteadyBlock"

-- Paleta dinámica de Lucid / Matugen
local bg = col("background", "#111318")
local fg = col("foreground", "#e2e2e9")
local tab_active_bg = col("active_tab_background", "#adc7ff")
local tab_active_fg = col("active_tab_foreground", "#111318")
local tab_inactive_bg = col("inactive_tab_background", "#44474f")
local tab_inactive_fg = col("inactive_tab_foreground", "#e2e2e9")

config.colors = {
  foreground = fg,
  background = bg,

  cursor_bg = col("cursor", fg),
  cursor_border = col("cursor", fg),
  cursor_fg = col("cursor_text_color", bg),

  selection_fg = col("selection_foreground", "#283041"),
  selection_bg = col("selection_background", "#bfc6dc"),

  split = tab_inactive_bg,

  ansi = {
    col("color0", "#111318"),
    col("color1", "#ffb4ab"),
    col("color2", "#adc7ff"),
    col("color3", "#bfc6dc"),
    col("color4", "#debcdf"),
    col("color5", "#435e91"),
    col("color6", "#d8e2ff"),
    col("color7", "#e2e2e9"),
  },
  brights = {
    col("color8", "#44474f"),
    col("color9", "#ffb4ab"),
    col("color10", "#adc7ff"),
    col("color11", "#bfc6dc"),
    col("color12", "#debcdf"),
    col("color13", "#435e91"),
    col("color14", "#d8e2ff"),
    col("color15", "#e2e2e9"),
  },

  tab_bar = {
    background = bg,
    active_tab = {
      bg_color = tab_active_bg,
      fg_color = tab_active_fg,
      intensity = "Bold",
    },
    inactive_tab = {
      bg_color = tab_inactive_bg,
      fg_color = tab_inactive_fg,
    },
    inactive_tab_hover = {
      bg_color = tab_active_bg,
      fg_color = tab_active_fg,
      italic = false,
    },
    new_tab = {
      bg_color = bg,
      fg_color = tab_inactive_fg,
    },
    new_tab_hover = {
      bg_color = tab_inactive_bg,
      fg_color = fg,
    },
  },
}

-- Velocidad de scroll con la rueda del mouse (en Wayland, ScrollByCurrentEventWheelDelta
-- suele interpretar el delta en píxeles y saltar demasiadas líneas por paso).
-- Ajusta `scroll_lines` (1 = más lento/suave, 2 = suave, 3 = estándar).
local scroll_lines = 2
config.alternate_buffer_wheel_scroll_speed = scroll_lines

-- Copiar automáticamente al portapapeles (Clipboard + PrimarySelection) al seleccionar con el mouse
-- y controlar el scroll con la rueda del mouse en Wayland
config.mouse_bindings = {
  {
    event = { Down = { streak = 1, button = { WheelUp = 1 } } },
    mods = "NONE",
    alt_screen = false,
    action = wezterm.action.ScrollByLine(-scroll_lines),
  },
  {
    event = { Down = { streak = 1, button = { WheelDown = 1 } } },
    mods = "NONE",
    alt_screen = false,
    action = wezterm.action.ScrollByLine(scroll_lines),
  },
  {
    event = { Down = { streak = 1, button = { WheelUp = 1 } } },
    mods = "SHIFT",
    alt_screen = false,
    action = wezterm.action.ScrollByLine(-scroll_lines),
  },
  {
    event = { Down = { streak = 1, button = { WheelDown = 1 } } },
    mods = "SHIFT",
    alt_screen = false,
    action = wezterm.action.ScrollByLine(scroll_lines),
  },
  {
    event = { Up = { streak = 1, button = "Left" } },
    mods = "NONE",
    action = wezterm.action.CompleteSelectionOrOpenLinkAtMouseCursor("ClipboardAndPrimarySelection"),
  },
  {
    event = { Up = { streak = 1, button = "Left" } },
    mods = "SHIFT",
    action = wezterm.action.CompleteSelectionOrOpenLinkAtMouseCursor("ClipboardAndPrimarySelection"),
  },
  {
    event = { Up = { streak = 1, button = "Left" } },
    mods = "ALT",
    action = wezterm.action.CompleteSelection("ClipboardAndPrimarySelection"),
  },
  {
    event = { Up = { streak = 1, button = "Left" } },
    mods = "SHIFT|ALT",
    action = wezterm.action.CompleteSelection("ClipboardAndPrimarySelection"),
  },
  {
    event = { Up = { streak = 2, button = "Left" } },
    mods = "NONE",
    action = wezterm.action.CompleteSelection("ClipboardAndPrimarySelection"),
  },
  {
    event = { Up = { streak = 3, button = "Left" } },
    mods = "NONE",
    action = wezterm.action.CompleteSelection("ClipboardAndPrimarySelection"),
  },
  {
    event = { Up = { streak = 2, button = "Left" } },
    mods = "SHIFT",
    action = wezterm.action.CompleteSelection("ClipboardAndPrimarySelection"),
  },
  {
    event = { Up = { streak = 3, button = "Left" } },
    mods = "SHIFT",
    action = wezterm.action.CompleteSelection("ClipboardAndPrimarySelection"),
  },
}

-- Copiar y pegar como en el resto del sistema (Ctrl+C / Ctrl+V).
-- Si no hay texto seleccionado, Ctrl+C envía la señal de interrupción normal (SIGINT).
config.keys = {
  {
    key = "c",
    mods = "CTRL",
    action = wezterm.action_callback(function(window, pane)
      local has_selection = window:get_selection_text_for_pane(pane) ~= ""
      if has_selection then
        window:perform_action(wezterm.action.CopyTo("ClipboardAndPrimarySelection"), pane)
        window:perform_action(wezterm.action.ClearSelection, pane)
      else
        window:perform_action(wezterm.action.SendKey({ key = "c", mods = "CTRL" }), pane)
      end
    end),
  },
  {
    key = "v",
    mods = "CTRL",
    action = wezterm.action.PasteFrom("Clipboard"),
  },
}

return config
