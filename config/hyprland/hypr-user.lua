------------------------------------
---- USER WINDOW & LAYOUT UTILS ----
------------------------------------
-- Loaded after modules.settings in hyprland.lua (preserved across Lucid updates).
-- Provides:
--   - Exact half/third/quarter/center window snapping (respecting bar reserved area & gaps)
--   - Interactive Move and Size submaps with Enter to accept and Esc to cancel & revert
--   - Maximize / Restore / Minimize helpers
--   - Layout & multi-window workspace presets for SUPER+Z

local M = {}

local function vec2(t)
    if type(t) ~= "table" then return 0, 0 end
    return tonumber(t.x or t.w or t.width or t[1]) or 0,
           tonumber(t.y or t.h or t.height or t[2]) or 0
end

local function reserved4(t)
    if type(t) ~= "table" then return 0, 0, 0, 0 end
    return tonumber(t.left or t[1]) or 0,
           tonumber(t.top or t[2]) or 0,
           tonumber(t.right or t[3]) or 0,
           tonumber(t.bottom or t[4]) or 0
end

local function gap_val(key, fallback)
    local ok, g = pcall(hl.get_config, key)
    if not ok or g == nil then return fallback end
    if type(g) == "number" then return g end
    if type(g) == "table" then
        return tonumber(g.top or g.left or g[1]) or fallback
    end
    return fallback
end

local function num_cfg(key, fallback)
    local ok, v = pcall(hl.get_config, key)
    if ok and type(v) == "number" then return v end
    return fallback
end

local function work_area(mon)
    mon = mon or hl.get_active_monitor() or (hl.get_monitors() or {})[1]
    if not mon then return 0, 0, 1280, 720 end
    local scale = tonumber(mon.scale) or 1
    if scale <= 0 then scale = 1 end
    local mw = (tonumber(mon.width) or 1280) / scale
    local mh = (tonumber(mon.height) or 720) / scale
    local tr = tonumber(mon.transform) or 0
    if tr == 1 or tr == 3 or tr == 5 or tr == 7 then
        mw, mh = mh, mw
    end
    local rl, rt, rr, rb = reserved4(mon.reserved)
    local mx = tonumber(mon.x) or 0
    local my = tonumber(mon.y) or 0
    return math.floor(mx + rl),
           math.floor(my + rt),
           math.floor(mw - rl - rr),
           math.floor(mh - rt - rb)
end

local function notify(msg, ms)
    pcall(hl.notification.create, {
        text     = msg,
        duration = ms or 2200,
    })
end

local function ensure_unfullscreen(w)
    local fs = w.fullscreen or 0
    local fc = w.fullscreen_client or 0
    if fs ~= 0 or fc ~= 0 then
        hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 0, client = 0, action = "set" }))
    end
end

local function ensure_floating(w)
    if not w.floating then
        hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    end
end

local function place_window(x, y, w, h)
    hl.dispatch(hl.dsp.window.resize({ x = math.max(100, math.floor(w)), y = math.max(80, math.floor(h)) }))
    hl.dispatch(hl.dsp.window.move({ x = math.floor(x), y = math.floor(y) }))
end

-- Snap the active window to an exact fraction of the monitor work area.
-- Zones: left, right, top, bottom, tl, tr, bl, br,
--        third_l, third_c, third_r, two_thirds_l, two_thirds_r,
--        center_lg, center_md
function M.snap(zone)
    local w = hl.get_active_window()
    if not w then return end

    ensure_unfullscreen(w)
    ensure_floating(w)

    local ux, uy, uw, uh = work_area(w.monitor)
    local gout = gap_val("general.gaps_out", 12)
    local gin  = gap_val("general.gaps_in", 4)
    local b    = num_cfg("general.border_size", 2)

    local ix = ux + gout + b
    local iy = uy + gout + b
    local iw = uw - 2 * gout - 2 * b
    local ih = uh - 2 * gout - 2 * b
    local gap = 2 * gin + 2 * b

    local half_w = math.floor((iw - gap) / 2)
    local half_h = math.floor((ih - gap) / 2)
    local third_w = math.floor((iw - 2 * gap) / 3)

    if zone == "left" then
        place_window(ix, iy, half_w, ih)
    elseif zone == "right" then
        place_window(ix + half_w + gap, iy, iw - half_w - gap, ih)
    elseif zone == "top" then
        place_window(ix, iy, iw, half_h)
    elseif zone == "bottom" then
        place_window(ix, iy + half_h + gap, iw, ih - half_h - gap)
    elseif zone == "tl" then
        place_window(ix, iy, half_w, half_h)
    elseif zone == "tr" then
        place_window(ix + half_w + gap, iy, iw - half_w - gap, half_h)
    elseif zone == "bl" then
        place_window(ix, iy + half_h + gap, half_w, ih - half_h - gap)
    elseif zone == "br" then
        place_window(ix + half_w + gap, iy + half_h + gap, iw - half_w - gap, ih - half_h - gap)
    elseif zone == "third_l" then
        place_window(ix, iy, third_w, ih)
    elseif zone == "third_c" then
        place_window(ix + third_w + gap, iy, third_w, ih)
    elseif zone == "third_r" then
        place_window(ix + 2 * (third_w + gap), iy, iw - 2 * (third_w + gap), ih)
    elseif zone == "two_thirds_l" then
        place_window(ix, iy, 2 * third_w + gap, ih)
    elseif zone == "two_thirds_r" then
        place_window(ix + third_w + gap, iy, iw - third_w - gap, ih)
    elseif zone == "center_lg" then
        local cw = math.floor(iw * 0.80)
        local ch = math.floor(ih * 0.82)
        place_window(ix + math.floor((iw - cw) / 2), iy + math.floor((ih - ch) / 2), cw, ch)
    elseif zone == "center_md" then
        local cw = math.floor(iw * 0.62)
        local ch = math.floor(ih * 0.68)
        place_window(ix + math.floor((iw - cw) / 2), iy + math.floor((ih - ch) / 2), cw, ch)
    end
end

function M.maximize()
    local w = hl.get_active_window()
    if not w then return end
    local fs = w.fullscreen or 0
    local fc = w.fullscreen_client or 0
    if fs == 0 then
        -- Paso 1: maximizar ocupando el área de ventanas sin tapar la barra superior
        hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 1, client = 0, action = "set" }))
    elseif fs == 1 or fc ~= 0 then
        -- Paso 2: cubrir toda la pantalla (incluida la barra), conservando la UI de la app (client = 0)
        hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 2, client = 0, action = "set" }))
    end
end

function M.unmaximize()
    local w = hl.get_active_window()
    if not w then return end
    local fs = w.fullscreen or 0
    if fs == 2 then
        -- Paso 1 hacia abajo: bajar de pantalla completa total a maximizada (sin tapar la barra)
        hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 1, client = 0, action = "set" }))
    elseif fs == 1 or (w.fullscreen_client or 0) ~= 0 then
        -- Paso 2 hacia abajo: volver al tamaño normal
        hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 0, client = 0, action = "set" }))
    end
end

function M.restore()
    local w = hl.get_active_window()
    if not w then return end
    local fs = w.fullscreen or 0
    if fs > 0 then
        ensure_unfullscreen(w)
    end
end

function M.minimize()
    local w = hl.get_active_window()
    if not w then return end
    hl.dispatch(hl.dsp.window.move({ workspace = "special:special", follow = false }))
end

---------------------------------------
---- INTERACTIVE MOVE & SIZE MODES ----
---------------------------------------

local edit_state = nil

function M.enter_move()
    local w = hl.get_active_window()
    if not w then return end
    local fs = w.fullscreen or 0
    if fs > 0 or not w.floating then
        notify("Move solo funciona en modo ventana (flotante)", 2000)
        return
    end
    local ox, oy = vec2(w.at)
    local ow, oh = vec2(w.size)
    edit_state = {
        mode = "move",
        floating = true,
        orig_x = ox, orig_y = oy,
        orig_w = ow, orig_h = oh,
        acc_dx = 0, acc_dy = 0,
    }
    hl.dispatch(hl.dsp.submap("user_win_move"))
    notify("Move: Flechas mover (Shift rápido) · Enter aceptar · Esc cancelar", 3500)
end

function M.enter_size()
    local w = hl.get_active_window()
    if not w then return end
    local fs = w.fullscreen or 0
    if fs > 0 then
        notify("Size no disponible en pantalla completa o maximizada", 2000)
        return
    end
    local ox, oy = vec2(w.at)
    local ow, oh = vec2(w.size)
    edit_state = {
        mode = "size",
        floating = w.floating == true,
        orig_x = ox, orig_y = oy,
        orig_w = ow, orig_h = oh,
        acc_dx = 0, acc_dy = 0,
    }
    hl.dispatch(hl.dsp.submap("user_win_size"))
    notify("Size: Flechas redimensionar (Shift rápido) · Enter aceptar · Esc cancelar", 3500)
end

local function step_move(dx, dy)
    if not edit_state then return end
    edit_state.acc_dx = edit_state.acc_dx + dx
    edit_state.acc_dy = edit_state.acc_dy + dy
    hl.dispatch(hl.dsp.window.move({ x = dx, y = dy, relative = true }))
end

local function step_size(dx, dy)
    if not edit_state then return end
    edit_state.acc_dx = edit_state.acc_dx + dx
    edit_state.acc_dy = edit_state.acc_dy + dy
    hl.dispatch(hl.dsp.window.resize({ x = dx, y = dy, relative = true }))
end

local function commit_edit()
    edit_state = nil
    hl.dispatch(hl.dsp.submap("reset"))
end

local function cancel_edit()
    local st = edit_state
    edit_state = nil
    hl.dispatch(hl.dsp.submap("reset"))
    if not st then return end
    if st.mode == "move" then
        hl.dispatch(hl.dsp.window.move({ x = st.orig_x, y = st.orig_y }))
    elseif st.mode == "size" then
        if st.floating then
            hl.dispatch(hl.dsp.window.resize({ x = st.orig_w, y = st.orig_h }))
            hl.dispatch(hl.dsp.window.move({ x = st.orig_x, y = st.orig_y }))
        else
            if st.acc_dx ~= 0 or st.acc_dy ~= 0 then
                hl.dispatch(hl.dsp.window.resize({ x = -st.acc_dx, y = -st.acc_dy, relative = true }))
            end
        end
    end
end

pcall(hl.define_submap, "user_win_move", function()
    hl.bind("left",          function() step_move(-30, 0) end,  { repeating = true })
    hl.bind("right",         function() step_move(30, 0) end,   { repeating = true })
    hl.bind("up",            function() step_move(0, -30) end,  { repeating = true })
    hl.bind("down",          function() step_move(0, 30) end,   { repeating = true })
    hl.bind("SHIFT + left",  function() step_move(-90, 0) end,  { repeating = true })
    hl.bind("SHIFT + right", function() step_move(90, 0) end,   { repeating = true })
    hl.bind("SHIFT + up",    function() step_move(0, -90) end,  { repeating = true })
    hl.bind("SHIFT + down",  function() step_move(0, 90) end,   { repeating = true })
    hl.bind("CTRL + left",   function() step_move(-8, 0) end,   { repeating = true })
    hl.bind("CTRL + right",  function() step_move(8, 0) end,    { repeating = true })
    hl.bind("CTRL + up",     function() step_move(0, -8) end,   { repeating = true })
    hl.bind("CTRL + down",   function() step_move(0, 8) end,    { repeating = true })
    hl.bind("Return",        commit_edit)
    hl.bind("KP_Enter",      commit_edit)
    hl.bind("Escape",        cancel_edit)
end)

pcall(hl.define_submap, "user_win_size", function()
    hl.bind("left",          function() step_size(-30, 0) end,  { repeating = true })
    hl.bind("right",         function() step_size(30, 0) end,   { repeating = true })
    hl.bind("up",            function() step_size(0, -30) end,  { repeating = true })
    hl.bind("down",          function() step_size(0, 30) end,   { repeating = true })
    hl.bind("SHIFT + left",  function() step_size(-90, 0) end,  { repeating = true })
    hl.bind("SHIFT + right", function() step_size(90, 0) end,   { repeating = true })
    hl.bind("SHIFT + up",    function() step_size(0, -90) end,  { repeating = true })
    hl.bind("SHIFT + down",  function() step_size(0, 90) end,   { repeating = true })
    hl.bind("CTRL + left",   function() step_size(-8, 0) end,   { repeating = true })
    hl.bind("CTRL + right",  function() step_size(8, 0) end,    { repeating = true })
    hl.bind("CTRL + up",     function() step_size(0, -8) end,   { repeating = true })
    hl.bind("CTRL + down",   function() step_size(0, 8) end,    { repeating = true })
    hl.bind("Return",        commit_edit)
    hl.bind("KP_Enter",      commit_edit)
    hl.bind("Escape",        cancel_edit)
end)

------------------------------------------
---- LAYOUTS & MULTI-WINDOW PRESETS ------
------------------------------------------

function M.set_layout(name, opts)
    local cfg = { ["general.layout"] = name }
    if type(opts) == "table" then
        for k, v in pairs(opts) do cfg[k] = v end
    end
    hl.config(cfg)
    notify("Layout: " .. name, 1800)
end

function M.tile_all()
    local ws = hl.get_active_workspace()
    if not ws then return end
    for _, w in ipairs(hl.get_windows() or {}) do
        if w.workspace and w.workspace.id == ws.id then
            if (w.fullscreen or 0) > 0 then
                hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "unset", window = w }))
                hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset", window = w }))
            end
            if w.floating then
                hl.dispatch(hl.dsp.window.float({ action = "toggle", window = w }))
            end
        end
    end
    notify("Ventanas acopladas al tiling", 1800)
end

-- Arrange visible windows on the active workspace into clean floating presets
function M.arrange_workspace(preset)
    local ws = hl.get_active_workspace()
    local mon = hl.get_active_monitor()
    if not ws or not mon then return end

    local wins = {}
    for _, w in ipairs(hl.get_windows() or {}) do
        if w.workspace and w.workspace.id == ws.id and w.mapped then
            wins[#wins + 1] = w
        end
    end
    if #wins == 0 then return end

    -- Keep active window first so it takes the primary slot
    local active = hl.get_active_window()
    if active then
        for i, w in ipairs(wins) do
            if w.address == active.address and i > 1 then
                table.remove(wins, i)
                table.insert(wins, 1, w)
                break
            end
        end
    end

    local ux, uy, uw, uh = work_area(mon)
    local gout = gap_val("general.gaps_out", 12)
    local gin  = gap_val("general.gaps_in", 4)
    local b    = num_cfg("general.border_size", 2)

    local ix = ux + gout + b
    local iy = uy + gout + b
    local iw = uw - 2 * gout - 2 * b
    local ih = uh - 2 * gout - 2 * b
    local gap = 2 * gin + 2 * b

    local function place_one(w, x, y, ww, hh)
        if (w.fullscreen or 0) > 0 then
            hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "unset", window = w }))
            hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset", window = w }))
        end
        if not w.floating then
            hl.dispatch(hl.dsp.window.float({ action = "toggle", window = w }))
        end
        hl.dispatch(hl.dsp.window.resize({ x = math.max(100, math.floor(ww)), y = math.max(80, math.floor(hh)), window = w }))
        hl.dispatch(hl.dsp.window.move({ x = math.floor(x), y = math.floor(y), window = w }))
    end

    if preset == "cols2" then
        local w1 = math.floor((iw - gap) / 2)
        place_one(wins[1], ix, iy, w1, ih)
        if wins[2] then place_one(wins[2], ix + w1 + gap, iy, iw - w1 - gap, ih) end
    elseif preset == "cols3" then
        local cw = math.floor((iw - 2 * gap) / 3)
        for i = 1, math.min(3, #wins) do
            local x = ix + (i - 1) * (cw + gap)
            local ww = (i == 3) and (iw - 2 * (cw + gap)) or cw
            place_one(wins[i], x, iy, ww, ih)
        end
    elseif preset == "master_stack" then
        local mw = math.floor((iw - gap) * 0.62)
        local sw = iw - mw - gap
        place_one(wins[1], ix, iy, mw, ih)
        local n = math.min(#wins - 1, 4)
        if n > 0 then
            local sh = math.floor((ih - (n - 1) * gap) / n)
            for i = 1, n do
                local y = iy + (i - 1) * (sh + gap)
                local hh = (i == n) and (ih - (n - 1) * (sh + gap)) or sh
                place_one(wins[i + 1], ix + mw + gap, y, sw, hh)
            end
        end
    elseif preset == "grid2x2" then
        local hw = math.floor((iw - gap) / 2)
        local hh = math.floor((ih - gap) / 2)
        local slots = {
            { ix,            iy,            hw,            hh },
            { ix + hw + gap, iy,            iw - hw - gap, hh },
            { ix,            iy + hh + gap, hw,            ih - hh - gap },
            { ix + hw + gap, iy + hh + gap, iw - hw - gap, ih - hh - gap },
        }
        for i = 1, math.min(4, #wins) do
            local s = slots[i]
            place_one(wins[i], s[1], s[2], s[3], s[4])
        end
    elseif preset == "rows2" then
        local hh = math.floor((ih - gap) / 2)
        place_one(wins[1], ix, iy, iw, hh)
        if wins[2] then place_one(wins[2], ix, iy + hh + gap, iw, ih - hh - gap) end
    end
end

-- Windows-style global text manipulation shortcuts (excl. terminals)
pcall(require, "hypr-win-text")

UserWin = M
return M
