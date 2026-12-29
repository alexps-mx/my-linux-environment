#!/usr/bin/env python3
"""Snap Layouts & Hyprland Layout Presets popup (SUPER + Z).

Includes:
  - All 4 built-in Hyprland layouts & orientations:
      Dwindle, Master (Left 50/60/70, Right, Top, Bottom, Center),
      Scrolling (50%, 67%, 33%), Monocle
  - Snap zones for the active window (halves, thirds, two-thirds, quarters, centered)
  - Multi-window workspace arrangement presets (2 cols, Master+Stack, 3 cols, 2x2 grid, 2 rows, Tile all)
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
from gi.repository import Gdk, Gtk, GtkLayerShell  # noqa: E402

PID_FILE = "/tmp/lucid-snap-layouts.pid"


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


def current_layout():
    try:
        out = subprocess.check_output(
            ["hyprctl", "getoption", "general:layout", "-j"],
            text=True,
            stderr=subprocess.DEVNULL,
        )
        return json.loads(out).get("str", "")
    except Exception:
        return ""


def load_palette():
    p = os.path.expanduser("~/.cache/quickshell/matugen.json")
    defaults = {
        "bg": "#1e1f24",
        "surface": "#282a30",
        "text": "#e6e8ee",
        "muted": "#9aa0ac",
        "accent": "#6fa3f7",
        "on_accent": "#0e1726",
        "border": "#3c404a",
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
    except Exception:
        pass
    return defaults


def run_delayed_eval(lua_expr):
    subprocess.Popen(
        ["bash", "-c", "sleep 0.03; hyprctl eval \"$1\" >/dev/null 2>&1", "_", lua_expr],
        start_new_session=True,
    )


LAYOUT_PRESETS = [
    ("Dwindle (espiral / divisiones)", "dwindle", "UserWin.set_layout('dwindle')"),
    ("Master · Izquierda 50 / 50", "master", "UserWin.set_layout('master', { ['master.orientation'] = 'left', ['master.mfact'] = 0.50 })"),
    ("Master · Izquierda 60 / 40", "master", "UserWin.set_layout('master', { ['master.orientation'] = 'left', ['master.mfact'] = 0.60 })"),
    ("Master · Izquierda 70 / 30", "master", "UserWin.set_layout('master', { ['master.orientation'] = 'left', ['master.mfact'] = 0.70 })"),
    ("Master · Derecha 60 / 40", "master", "UserWin.set_layout('master', { ['master.orientation'] = 'right', ['master.mfact'] = 0.60 })"),
    ("Master · Arriba (horizontal)", "master", "UserWin.set_layout('master', { ['master.orientation'] = 'top', ['master.mfact'] = 0.55 })"),
    ("Master · Abajo (horizontal)", "master", "UserWin.set_layout('master', { ['master.orientation'] = 'bottom', ['master.mfact'] = 0.55 })"),
    ("Master · Centro (3 columnas)", "master", "UserWin.set_layout('master', { ['master.orientation'] = 'center', ['master.mfact'] = 0.55 })"),
    ("Scrolling · Columnas 50%", "scrolling", "UserWin.set_layout('scrolling', { ['scrolling.column_width'] = 0.50 })"),
    ("Scrolling · Columnas 67%", "scrolling", "UserWin.set_layout('scrolling', { ['scrolling.column_width'] = 0.67 })"),
    ("Scrolling · Columnas 33%", "scrolling", "UserWin.set_layout('scrolling', { ['scrolling.column_width'] = 0.33 })"),
    ("Monocle (apiladas completas)", "monocle", "UserWin.set_layout('monocle')"),
]

SNAP_ZONES = [
    ("◧  Mitad Izquierda (50%)", "UserWin.snap('left')"),
    ("◨  Mitad Derecha (50%)", "UserWin.snap('right')"),
    ("⬒  Mitad Superior (50%)", "UserWin.snap('top')"),
    ("⬓  Mitad Inferior (50%)", "UserWin.snap('bottom')"),
    ("▎  Tercio Izquierdo (1/3)", "UserWin.snap('third_l')"),
    ("┃  Tercio Central (1/3)", "UserWin.snap('third_c')"),
    ("▕  Tercio Derecho (1/3)", "UserWin.snap('third_r')"),
    ("▌  Dos Tercios Izq (2/3)", "UserWin.snap('two_thirds_l')"),
    ("▐  Dos Tercios Der (2/3)", "UserWin.snap('two_thirds_r')"),
    ("◰  Cuarto Sup-Izquierda", "UserWin.snap('tl')"),
    ("◳  Cuarto Sup-Derecha", "UserWin.snap('tr')"),
    ("◱  Cuarto Inf-Izquierda", "UserWin.snap('bl')"),
    ("◲  Cuarto Inf-Derecha", "UserWin.snap('br')"),
    ("▣  Centrada Grande (80%)", "UserWin.snap('center_lg')"),
    ("▢  Centrada Mediana (62%)", "UserWin.snap('center_md')"),
]

WORKSPACE_PRESETS = [
    ("▮▮  2 Columnas (50 / 50)", "UserWin.arrange_workspace('cols2')"),
    ("▮⧠  Principal + Apiladas (62 / 38)", "UserWin.arrange_workspace('master_stack')"),
    ("▮▮▮  3 Columnas (33 / 33 / 33)", "UserWin.arrange_workspace('cols3')"),
    ("⊞  Cuadrícula 2×2", "UserWin.arrange_workspace('grid2x2')"),
    ("═  2 Filas (Arriba / Abajo)", "UserWin.arrange_workspace('rows2')"),
    ("↺  Re-acoplar todas al tiling", "UserWin.tile_all()"),
]


class SnapLayoutsWindow(Gtk.Window):
    def __init__(self, active_layout):
        super().__init__(type=Gtk.WindowType.TOPLEVEL)
        self.pending_action = None

        GtkLayerShell.init_for_window(self)
        GtkLayerShell.set_layer(self, GtkLayerShell.Layer.OVERLAY)
        GtkLayerShell.set_namespace(self, "lucid-snaplayouts")
        GtkLayerShell.set_keyboard_mode(self, GtkLayerShell.KeyboardMode.EXCLUSIVE)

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
        .panel {{
            background-color: {pal["bg"]};
            border: 1px solid {pal["border"]};
            border-radius: 16px;
            padding: 14px 16px;
        }}
        .title {{
            color: {pal["text"]};
            font-size: 15px;
            font-weight: 700;
        }}
        .subtitle {{
            color: {pal["muted"]};
            font-size: 11px;
        }}
        .section-title {{
            color: {pal["accent"]};
            font-size: 11px;
            font-weight: 700;
            margin-bottom: 4px;
        }}
        .item-btn {{
            background-color: {pal["surface"]};
            border: 1px solid transparent;
            border-radius: 8px;
            padding: 5px 10px;
            color: {pal["text"]};
            font-size: 12px;
        }}
        .item-btn:hover, .item-btn:focus {{
            background-color: {pal["accent"]};
            color: {pal["on_accent"]};
            outline: none;
        }}
        .item-btn.current {{
            border-color: {pal["accent"]};
        }}
        """
        provider = Gtk.CssProvider()
        provider.load_from_data(css.encode("utf-8"))
        Gtk.StyleContext.add_provider_for_screen(
            screen, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )

        outer = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        outer.get_style_context().add_class("panel")
        self.add(outer)

        header = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
        t = Gtk.Label(label="Snap Layouts & Distribución")
        t.get_style_context().add_class("title")
        t.set_xalign(0.0)
        sub = Gtk.Label(label=f"Layout actual: {active_layout or 'desconocido'}  ·  Esc para cerrar")
        sub.get_style_context().add_class("subtitle")
        sub.set_xalign(1.0)
        header.pack_start(t, True, True, 0)
        header.pack_end(sub, False, False, 0)
        outer.pack_start(header, False, False, 0)

        cols = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=14)
        outer.pack_start(cols, True, True, 0)

        def make_col(title_text):
            box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
            lbl = Gtk.Label(label=title_text)
            lbl.get_style_context().add_class("section-title")
            lbl.set_xalign(0.0)
            box.pack_start(lbl, False, False, 0)
            cols.pack_start(box, True, True, 0)
            return box

        def add_btn(box, label, lua_expr, is_current=False):
            btn = Gtk.Button()
            lbl = Gtk.Label(label=label)
            lbl.set_xalign(0.0)
            btn.add(lbl)
            ctx = btn.get_style_context()
            ctx.add_class("item-btn")
            if is_current:
                ctx.add_class("current")
            btn.connect("clicked", lambda _b, e=lua_expr: self.trigger(e))
            box.pack_start(btn, False, False, 0)
            return btn

        col1 = make_col("LAYOUTS DE HYPRLAND")
        for label, lname, lua_expr in LAYOUT_PRESETS:
            add_btn(col1, label, lua_expr, is_current=(lname == active_layout))

        col2 = make_col("SNAP ZONES (VENTANA ACTIVA)")
        for label, lua_expr in SNAP_ZONES:
            add_btn(col2, label, lua_expr)

        col3 = make_col("PRESETS DEL WORKSPACE")
        for label, lua_expr in WORKSPACE_PRESETS:
            add_btn(col3, label, lua_expr)

        self.has_focus = False
        self.connect("key-press-event", self.on_key)
        self.connect("focus-in-event", lambda *_: setattr(self, "has_focus", True))
        self.connect("focus-out-event", lambda *_: self.close_now() if self.has_focus else None)
        self.connect("destroy", lambda *_: Gtk.main_quit())

    def trigger(self, lua_expr):
        self.pending_action = lua_expr
        self.close_now()

    def close_now(self):
        self.hide()
        Gtk.main_quit()

    def on_key(self, _w, event):
        if event.keyval == Gdk.KEY_Escape:
            self.close_now()
            return True
        return False


def main():
    toggle_existing()
    try:
        win = SnapLayoutsWindow(current_layout())
        win.show_all()
        Gtk.main()
        if win.pending_action:
            run_delayed_eval(win.pending_action)
    finally:
        cleanup_pid()


if __name__ == "__main__":
    main()
