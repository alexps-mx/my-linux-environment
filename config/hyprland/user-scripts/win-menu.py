#!/usr/bin/env python3
"""Windows-style Alt+Space system menu for Hyprland (GTK3 + GtkLayerShell).

Single-key accelerators:
  R -> Restore
  M -> Move   (enabled only in windowed/floating mode, not maximized/fullscreen)
  S -> Size   (enabled when not maximized/fullscreen)
  N -> Minimize (moves to scratchpad special:special)
  X -> Maximize
  C -> Close
"""

import json
import os
import signal
import subprocess
import sys

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, GLib, Gtk, GtkLayerShell  # noqa: E402

PID_FILE = "/tmp/lucid-win-menu.pid"


def toggle_existing():
    if os.path.exists(PID_FILE):
        try:
            pid = int(open(PID_FILE).read().strip())
            if pid != os.getpid():
                os.kill(pid, signal.SIGTERM)
                try:
                    os.remove(PID_FILE)
                except OSError:
                    pass
                sys.exit(0)
        except (ValueError, ProcessLookupError, PermissionError, OSError):
            pass
    with open(PID_FILE, "w") as f:
        f.write(str(os.getpid()))


def cleanup_pid():
    try:
        if os.path.exists(PID_FILE) and int(open(PID_FILE).read().strip()) == os.getpid():
            os.remove(PID_FILE)
    except Exception:
        pass


def hypr_json(cmd):
    try:
        out = subprocess.check_output(["hyprctl", cmd, "-j"], text=True, stderr=subprocess.DEVNULL)
        return json.loads(out)
    except Exception:
        return None


def load_palette():
    p = os.path.expanduser("~/.cache/quickshell/matugen.json")
    defaults = {
        "bg": "#1e1f24",
        "surface": "#282a30",
        "text": "#e6e8ee",
        "muted": "#8e94a0",
        "accent": "#6fa3f7",
        "on_accent": "#0e1726",
        "border": "#3c404a",
        "danger": "#f28b82",
    }
    try:
        data = json.load(open(p))
        colors = data.get("colors", data)
        if isinstance(colors, dict):
            def pick(key, fb):
                v = colors.get(key)
                if isinstance(v, dict):
                    v = v.get("dark") or v.get("default") or next(iter(v.values()), None)
                return v if isinstance(v, str) and v.startswith("#") else fb

            defaults["bg"] = pick("surface_container", pick("surface", defaults["bg"]))
            defaults["surface"] = pick("surface_container_high", defaults["surface"])
            defaults["text"] = pick("on_surface", defaults["text"])
            defaults["muted"] = pick("on_surface_variant", defaults["muted"])
            defaults["accent"] = pick("primary", defaults["accent"])
            defaults["on_accent"] = pick("on_primary", defaults["on_accent"])
            defaults["border"] = pick("outline_variant", defaults["border"])
            defaults["danger"] = pick("error", defaults["danger"])
    except Exception:
        pass
    return defaults


def run_delayed_eval(lua_expr):
    # Detach and give the compositor ~40ms after the layer closes to return focus cleanly
    subprocess.Popen(
        ["bash", "-c", "sleep 0.04; hyprctl eval \"$1\" >/dev/null 2>&1", "_", lua_expr],
        start_new_session=True,
    )


class WinMenu(Gtk.Window):
    def __init__(self, win_info, mon_info):
        super().__init__(type=Gtk.WindowType.TOPLEVEL)
        self.win_info = win_info
        self.pending_action = None

        floating = bool(win_info.get("floating", False))
        fs = int(win_info.get("fullscreen", 0) or 0)

        # (key_char, markup_label, hint_right, enabled, lua_expr, is_danger)
        self.items = [
            ("r", "<u>R</u>estore", "", fs > 0, "UserWin.restore()", False),
            ("m", "<u>M</u>ove", "" if (floating and fs == 0) else "flotante", floating and fs == 0, "UserWin.enter_move()", False),
            ("s", "<u>S</u>ize", "", fs == 0, "UserWin.enter_size()", False),
            ("n", "Mi<u>n</u>imize", "", True, "UserWin.minimize()", False),
            ("x", "Ma<u>x</u>imize", "", fs != 1, "UserWin.maximize()", False),
            (None, None, None, False, None, False),  # separator
            ("c", "<u>C</u>lose", "Alt+F4", True, "hl.dispatch(hl.dsp.window.close())", True),
        ]

        # Layer-shell overlay so tiling is never disturbed
        GtkLayerShell.init_for_window(self)
        GtkLayerShell.set_layer(self, GtkLayerShell.Layer.OVERLAY)
        GtkLayerShell.set_namespace(self, "lucid-winmenu")
        GtkLayerShell.set_keyboard_mode(self, GtkLayerShell.KeyboardMode.EXCLUSIVE)
        GtkLayerShell.set_anchor(self, GtkLayerShell.Edge.TOP, True)
        GtkLayerShell.set_anchor(self, GtkLayerShell.Edge.LEFT, True)

        # Position near the top-left of the active window, clamped inside the monitor
        mx = int(mon_info.get("x", 0)) if mon_info else 0
        my = int(mon_info.get("y", 0)) if mon_info else 0
        scale = float(mon_info.get("scale", 1) or 1) if mon_info else 1.0
        mw = int((mon_info.get("width", 1280) if mon_info else 1280) / scale)
        mh = int((mon_info.get("height", 800) if mon_info else 800) / scale)
        res = mon_info.get("reserved", [0, 0, 0, 0]) if mon_info else [0, 0, 0, 0]
        at = win_info.get("at", [mx + 40, my + 60])
        wx = max(int(res[0]) + 10, min(int(at[0]) - mx + 12, mw - 240))
        wy = max(int(res[1]) + 10, min(int(at[1]) - my + 12, mh - 280))
        GtkLayerShell.set_margin(self, GtkLayerShell.Edge.LEFT, wx)
        GtkLayerShell.set_margin(self, GtkLayerShell.Edge.TOP, wy)

        self.set_decorated(False)
        self.set_resizable(False)
        self.set_app_paintable(True)
        screen = self.get_screen()
        visual = screen.get_rgba_visual()
        if visual is not None:
            self.set_visual(visual)

        pal = load_palette()
        css = f"""
        window {{
            background-color: transparent;
        }}
        .menu-card {{
            background-color: {pal["bg"]};
            border: 1px solid {pal["border"]};
            border-radius: 12px;
            padding: 6px;
        }}
        .menu-item {{
            background: transparent;
            border: none;
            border-radius: 8px;
            padding: 6px 12px;
            color: {pal["text"]};
            font-size: 13px;
            min-width: 185px;
        }}
        .menu-item:hover, .menu-item.selected {{
            background-color: {pal["accent"]};
            color: {pal["on_accent"]};
        }}
        .menu-item.danger:hover, .menu-item.danger.selected {{
            background-color: {pal["danger"]};
            color: #111111;
        }}
        .menu-item:disabled {{
            color: {pal["muted"]};
            opacity: 0.45;
        }}
        .hint {{
            font-size: 11px;
            opacity: 0.7;
        }}
        separator {{
            background-color: {pal["border"]};
            margin: 4px 6px;
            min-height: 1px;
        }}
        """
        provider = Gtk.CssProvider()
        provider.load_from_data(css.encode("utf-8"))
        Gtk.StyleContext.add_provider_for_screen(
            screen, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )

        card = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        card.get_style_context().add_class("menu-card")
        self.add(card)

        self.buttons = []
        self.enabled_indices = []
        for idx, (key, markup, hint, enabled, lua_expr, is_danger) in enumerate(self.items):
            if key is None:
                card.pack_start(Gtk.Separator(orientation=Gtk.Orientation.HORIZONTAL), False, False, 0)
                continue
            btn = Gtk.Button()
            btn.set_can_focus(False)
            btn.set_sensitive(enabled)
            ctx = btn.get_style_context()
            ctx.add_class("menu-item")
            if is_danger:
                ctx.add_class("danger")

            row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
            lbl = Gtk.Label()
            lbl.set_markup(markup)
            lbl.set_xalign(0.0)
            row.pack_start(lbl, True, True, 0)
            if hint:
                hlbl = Gtk.Label(label=hint)
                hlbl.get_style_context().add_class("hint")
                hlbl.set_xalign(1.0)
                row.pack_end(hlbl, False, False, 0)
            btn.add(row)
            btn.connect("clicked", lambda _b, e=lua_expr: self.trigger(e))
            card.pack_start(btn, False, False, 0)
            self.buttons.append((key, btn, lua_expr, enabled))
            if enabled:
                self.enabled_indices.append(len(self.buttons) - 1)

        self.sel_pos = 0
        self.update_selection()

        self.has_focus = False
        self.connect("key-press-event", self.on_key)
        self.connect("focus-in-event", lambda *_: setattr(self, "has_focus", True))
        self.connect("focus-out-event", lambda *_: self.close_now() if self.has_focus else None)
        self.connect("destroy", lambda *_: Gtk.main_quit())

    def update_selection(self):
        active_idx = self.enabled_indices[self.sel_pos] if self.enabled_indices else -1
        for i, (_k, btn, _e, _en) in enumerate(self.buttons):
            ctx = btn.get_style_context()
            if i == active_idx:
                ctx.add_class("selected")
            else:
                ctx.remove_class("selected")

    def trigger(self, lua_expr):
        self.pending_action = lua_expr
        self.close_now()

    def close_now(self):
        self.hide()
        Gtk.main_quit()

    def on_key(self, _w, event):
        kv = event.keyval
        if kv == Gdk.KEY_Escape:
            self.close_now()
            return True
        if kv in (Gdk.KEY_Return, Gdk.KEY_KP_Enter):
            if self.enabled_indices:
                _k, _b, lua_expr, _en = self.buttons[self.enabled_indices[self.sel_pos]]
                self.trigger(lua_expr)
            return True
        if kv == Gdk.KEY_Down and self.enabled_indices:
            self.sel_pos = (self.sel_pos + 1) % len(self.enabled_indices)
            self.update_selection()
            return True
        if kv == Gdk.KEY_Up and self.enabled_indices:
            self.sel_pos = (self.sel_pos - 1) % len(self.enabled_indices)
            self.update_selection()
            return True

        uni = Gdk.keyval_to_unicode(kv)
        if uni:
            ch = chr(uni).lower()
            for key, _btn, lua_expr, enabled in self.buttons:
                if key == ch:
                    if enabled:
                        self.trigger(lua_expr)
                    return True
        return False


def main():
    toggle_existing()
    try:
        win_info = hypr_json("activewindow")
        if not win_info or not win_info.get("address"):
            return
        mons = hypr_json("monitors") or []
        mon_info = next((m for m in mons if m.get("focused")), mons[0] if mons else None)

        menu = WinMenu(win_info, mon_info)
        menu.show_all()
        Gtk.main()
        if menu.pending_action:
            run_delayed_eval(menu.pending_action)
    finally:
        cleanup_pid()


if __name__ == "__main__":
    main()
