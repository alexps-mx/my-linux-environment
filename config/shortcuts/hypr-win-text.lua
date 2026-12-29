-----------------------------------------------------------
---- WINDOWS-STYLE TEXT MANIPULATION SHORTCUTS (GLOBAL) ---
-----------------------------------------------------------
-- Loaded from hypr-user.lua (preserved across Lucid updates).
--
-- Design principles:
--   1. Leave every shortcut that already works natively with Ctrl on Linux
--      (Ctrl+Arrows, Ctrl+Shift+Arrows, Home/End, Ctrl+Home/End,
--      Ctrl+Backspace/Delete, Ctrl+A/C/X/V/Z/F, arrows, Shift+arrows)
--      completely untouched (zero unnecessary synthetic keypresses).
--   2. Bridge the real Windows-vs-Linux gap globally:
--        Ctrl+Y (Windows Redo) -> Ctrl+Shift+Z (Linux GTK3/Qt5/Qt6 Redo)
--      while preserving native Ctrl+Y in apps that already handle it natively
--      (e.g. LibreOffice) and NEVER intercepting any terminal emulator,
--      multiplexer, shell, or terminal/modal editor.
--   3. Terminal protection uses BOTH Hyprland native window rules (+terminal
--      tag) AND dynamic bind:set_enabled(false/true) on focus/workspace/layer
--      changes, plus a runtime guard inside the callback. When a terminal is
--      focused, the Ctrl+Y bind is disabled at the compositor level so raw
--      key events reach the terminal untouched.

local M = {}

-- Exact (case-insensitive) window classes for terminal emulators and TUIs
local TERMINAL_CLASSES = {
    -- Installed on this system
    ["org.wezfurlong.wezterm"]  = true,
    ["wezterm"]                 = true,
    ["wezterm-gui"]             = true,
    ["kitty"]                   = true,
    ["net.kovidgoyal.kitty"]    = true,
    ["lucid.htop"]              = true,
    -- Other common Linux terminal emulators
    ["alacritty"]               = true,
    ["foot"]                    = true,
    ["footclient"]              = true,
    ["org.codeberg.dnkl.foot"]  = true,
    ["com.mitchellh.ghostty"]   = true,
    ["ghostty"]                 = true,
    ["org.kde.konsole"]         = true,
    ["konsole"]                 = true,
    ["org.gnome.terminal"]      = true,
    ["gnome-terminal-server"]   = true,
    ["org.gnome.console"]       = true,
    ["kgx"]                     = true,
    ["org.gnome.ptyxis"]        = true,
    ["ptyxis"]                  = true,
    ["com.raggesilver.blackbox"]= true,
    ["xfce4-terminal"]          = true,
    ["tilix"]                   = true,
    ["terminator"]              = true,
    ["xterm"]                   = true,
    ["uxterm"]                  = true,
    ["rxvt"]                    = true,
    ["urxvt"]                   = true,
    ["st"]                      = true,
    ["st-256color"]             = true,
    ["rio"]                     = true,
    ["contour"]                 = true,
    ["tabby"]                   = true,
    ["hyper"]                   = true,
    ["sakura"]                  = true,
    ["terminology"]             = true,
    ["guake"]                   = true,
    ["yakuake"]                 = true,
    ["tilda"]                   = true,
    ["warp"]                    = true,
    ["dev.warp.warp"]           = true,
    ["cool-retro-term"]         = true,
    ["lxterminal"]              = true,
    ["mate-terminal"]           = true,
    ["qterminal"]               = true,
    ["deepin-terminal"]         = true,
    -- GUI wrappers for modal/terminal editors where Ctrl+Y has editor semantics
    ["neovide"]                 = true,
    ["nvim-qt"]                 = true,
    ["gvim"]                    = true,
    ["vim"]                     = true,
    ["emacs"]                   = true,
    ["emacsclient"]             = true,
}

-- Patterns (Lua patterns on lowercased class) for apps where Ctrl+Y is already
-- native Redo and Ctrl+Shift+Z may not be bound, or additional terminal classes.
local NATIVE_CTRL_Y_PATTERNS = {
    "^libreoffice",
    "^soffice",
    "^onlyoffice",
    "^wps$",
    "^et$",
    "^wpp$",
}

-- Tag terminal windows natively via Hyprland window rules so they can also be
-- inspected or extended using Hyprland's built-in tag system.
local TERMINAL_CLASS_REGEX =
    "(?i)^(org\\.wezfurlong\\.wezterm|wezterm|wezterm-gui|kitty|net\\.kovidgoyal\\.kitty|lucid\\.htop|" ..
    "alacritty|foot|footclient|org\\.codeberg\\.dnkl\\.foot|com\\.mitchellh\\.ghostty|ghostty|" ..
    "org\\.kde\\.konsole|konsole|org\\.gnome\\.terminal|gnome-terminal-server|org\\.gnome\\.console|kgx|" ..
    "org\\.gnome\\.ptyxis|ptyxis|com\\.raggesilver\\.blackbox|xfce4-terminal|tilix|terminator|" ..
    "xterm|uxterm|rxvt|urxvt|st|st-256color|rio|contour|tabby|hyper|sakura|terminology|" ..
    "guake|yakuake|tilda|warp|dev\\.warp\\.warp|cool-retro-term|lxterminal|mate-terminal|qterminal|" ..
    "neovide|nvim-qt|gvim|emacs|emacsclient)$"

pcall(hl.window_rule, {
    name  = "tag-win-text-terminals",
    match = { class = TERMINAL_CLASS_REGEX },
    tag   = "+terminal",
})

local function lower(s)
    return string.lower(tostring(s or ""))
end

local function has_terminal_tag(w)
    if type(w.tags) ~= "table" then return false end
    for _, t in pairs(w.tags) do
        local tl = lower(t)
        if tl == "terminal" or tl == "terminal*" then
            return true
        end
    end
    return false
end

function M.is_terminal(w)
    if not w then return false end
    if has_terminal_tag(w) then return true end
    local cls  = lower(w.class)
    local icls = lower(w.initial_class)
    if TERMINAL_CLASSES[cls] or TERMINAL_CLASSES[icls] then
        return true
    end
    return false
end

function M.is_excluded(w)
    if not w then return true end
    if M.is_terminal(w) then return true end
    local cls  = lower(w.class)
    local icls = lower(w.initial_class)
    for _, pat in ipairs(NATIVE_CTRL_Y_PATTERNS) do
        if cls:match(pat) or icls:match(pat) then
            return true
        end
    end
    return false
end

local function has_exclusive_layer()
    local ok, layers = pcall(hl.get_layers)
    if not ok or type(layers) ~= "table" then return false end
    for _, l in ipairs(layers) do
        if l.mapped and l.keyboard_interactivity == 1 then
            return true
        end
    end
    return false
end

M.enabled = true
M.redo_bind = nil

local function should_intercept_redo()
    if not M.enabled then return false end
    if has_exclusive_layer() then return false end
    local w = hl.get_active_window()
    if not w then return false end
    return not M.is_excluded(w)
end

function M.sync()
    if not M.redo_bind then return end
    local active = should_intercept_redo()
    pcall(function() M.redo_bind:set_enabled(active) end)
end

local function on_ctrl_y()
    if not M.enabled or has_exclusive_layer() then return end
    local w = hl.get_active_window()
    if not w or M.is_excluded(w) then return end
    hl.dispatch(hl.dsp.send_shortcut({
        mods   = "CTRL SHIFT",
        key    = "Z",
        window = w,
    }))
end

M.redo_bind = hl.bind("CTRL + Y", on_ctrl_y, {
    repeating   = true,
    description = "Redo (Windows Ctrl+Y -> Ctrl+Shift+Z, excl. terminals)",
})

-- Keep the bind disabled whenever a terminal, excluded app, or exclusive layer
-- has focus so Hyprland does not intercept Ctrl+Y at all in those contexts.
local SYNC_EVENTS = {
    "window.active",
    "window.class",
    "window.title",
    "window.close",
    "workspace.active",
    "workspace.special_active",
    "layer.opened",
    "layer.closed",
    "config.reloaded",
}

for _, ev in ipairs(SYNC_EVENTS) do
    pcall(hl.on, ev, function()
        pcall(M.sync)
    end)
end

-- Initial sync for whatever window is focused at reload/startup
pcall(M.sync)

function M.set_enabled(on)
    M.enabled = on == true
    M.sync()
end

WinTextShortcuts = M
return M
