"""Shared bits for the shell popups (app-menu, sysinfo, volume): GTK3 + gtk-layer-shell.

A popup is a full-screen transparent overlay (below the bar) holding one panel in a corner:
- click on the transparent area, Esc, or running the same popup again -> close
- opening another popup closes the current one (one popup at a time)
Palette: ~/.config/theme/colors.css. Square, flat.
"""
import os
import signal

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, Gio, GLib, Gtk, GtkLayerShell  # noqa: E402,F401

PIDFILE = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "shell-popup.pid")

BASE_CSS = """
@import url("file://COLORS");
* { font-family: "Pretendard JP Variable", sans-serif; font-size: 14px; border-radius: 0; box-shadow: none; }
window.shell-popup { background: transparent; }
.panel { background: @bl_bg; border: 1px solid @bl_border; color: @bl_fg; }
.mono { font-family: "CodexMono EA Nerd", monospace; }
.muted { color: @bl_muted; }
.heading { color: @bl_muted; font-size: 12px; font-weight: 600; }
.big { font-size: 16px; font-weight: 600; }
levelbar trough { background: @bl_surface2; border: none; padding: 0; min-height: 6px; }
levelbar block { border: none; min-height: 6px; min-width: 1px; }
levelbar block.filled { background: @bl_accent; }
levelbar block.empty { background: transparent; }
levelbar.hot block.filled { background: @bl_urgent; }
scale trough { background: @bl_surface2; min-height: 4px; border: none; }
scale highlight { background: @bl_accent; border: none; }
scale slider { background: @bl_fg; min-width: 12px; min-height: 12px; margin: -5px 0; border: none; }
button { background: @bl_surface; color: @bl_fg; border: 1px solid @bl_border; padding: 2px 10px; }
button:hover { border-color: @bl_accent; }
button:checked { background: @bl_accent2; color: #ffffff; border-color: @bl_accent2; }
"""


def claim(name):
    """One popup at a time. Returns False if the same popup was open (it is now closed: toggle)."""
    try:
        with open(PIDFILE) as f:
            pid, old = f.read().split(None, 1)
        os.kill(int(pid), signal.SIGTERM)
        if old.strip() == name:
            return False
    except (OSError, ValueError):
        pass
    with open(PIDFILE, "w") as f:
        f.write(f"{os.getpid()} {name}")
    return True


def release():
    try:
        with open(PIDFILE) as f:
            if f.read().split(None, 1)[0] == str(os.getpid()):
                os.unlink(PIDFILE)
    except (OSError, IndexError):
        pass


def load_css(extra=""):
    colors = os.path.expanduser("~/.config/theme/colors.css")
    prov = Gtk.CssProvider()
    prov.load_from_data((BASE_CSS.replace("COLORS", colors) + extra).encode())
    Gtk.StyleContext.add_provider_for_screen(
        Gdk.Screen.get_default(), prov, Gtk.STYLE_PROVIDER_PRIORITY_USER + 1)


def label(text="", *classes, xalign=0.0):
    w = Gtk.Label(label=text, xalign=xalign)
    for c in classes:
        w.get_style_context().add_class(c)
    return w


class Popup:
    """Overlay window with `panel` placed at the top-left or top-right corner."""

    def __init__(self, name, panel, corner="right", css=""):
        self.name = name
        load_css(css)
        win = self.win = Gtk.Window()
        win.get_style_context().add_class("shell-popup")
        visual = win.get_screen().get_rgba_visual()
        if visual:
            win.set_visual(visual)
        win.set_app_paintable(True)
        GtkLayerShell.init_for_window(win)
        GtkLayerShell.set_namespace(win, "shell-popup")
        GtkLayerShell.set_layer(win, GtkLayerShell.Layer.OVERLAY)
        for edge in (GtkLayerShell.Edge.TOP, GtkLayerShell.Edge.BOTTOM,
                     GtkLayerShell.Edge.LEFT, GtkLayerShell.Edge.RIGHT):
            GtkLayerShell.set_anchor(win, edge, True)
        GtkLayerShell.set_keyboard_mode(win, GtkLayerShell.KeyboardMode.EXCLUSIVE)

        backdrop = Gtk.EventBox()
        backdrop.set_visible_window(False)
        backdrop.connect("button-press-event", lambda *_: self.quit())
        holder = Gtk.EventBox()  # swallows clicks inside the panel so they don't close it
        holder.connect("button-press-event", lambda *_: True)
        frame = Gtk.Box()  # the bordered box; the panel's own margins become inner padding
        frame.get_style_context().add_class("panel")
        frame.add(panel)
        holder.add(frame)
        holder.set_halign(Gtk.Align.START if corner == "left" else Gtk.Align.END)
        holder.set_valign(Gtk.Align.START)
        holder.set_margin_end(0 if corner == "left" else 6)
        backdrop.add(holder)
        win.add(backdrop)

        win.connect("key-press-event", lambda _w, e: e.keyval == Gdk.KEY_Escape and self.quit())
        win.connect("destroy", lambda *_: self.quit())
        GLib.unix_signal_add(GLib.PRIORITY_DEFAULT, signal.SIGTERM, self.quit)

    def quit(self, *_):
        release()
        Gtk.main_quit()
        return False

    def run(self):
        self.win.show_all()
        Gtk.main()


def pad(widget, top=12, side=14):
    widget.set_margin_top(top)
    widget.set_margin_bottom(top)
    widget.set_margin_start(side)
    widget.set_margin_end(side)
    return widget
