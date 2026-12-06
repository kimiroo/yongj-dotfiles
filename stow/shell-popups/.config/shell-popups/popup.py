"""Shared bits for the shell popups (app-menu, sysinfo, volume, ...): GTK3 + gtk-layer-shell.

Two ways to run a popup module (each module exposes create(arg) -> (panel, corner, css)):
- resident: popupd keeps GTK loaded and opens popups on request (fast; see ./open)
- standalone: `./<module> [arg]` (fallback when popupd is not running)

A popup is a full-screen transparent overlay (below the bar) holding one panel in a corner:
- click on the transparent area, Esc, or running the same popup again -> close
- opening another popup closes the current one (one popup at a time)
Palette: ~/.config/theme/colors.css. Square, flat.
"""
import json
import os
import signal
import subprocess

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, Gio, GLib, Gtk, GtkLayerShell  # noqa: E402,F401

PIDFILE = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "shell-popup.pid")

BASE_CSS = """
@import url("file://COLORS");
* { font-family: "Pretendard JP Variable", sans-serif; font-size: 14px; border-radius: 0; box-shadow: none; }
* { outline: none; }  /* no dotted keyboard-focus ring */
window.shell-popup { background: transparent; }
.panel { background: @bl_bg; border: 1px solid @bl_border; color: @bl_fg; }
.mono { font-family: "CodexMono EA Nerd", monospace; }
.muted { color: @bl_muted; }
/* One look for every panel: title 14px/600, section heading 12px muted, rows 14px.
   Panels have no outer padding: rows run edge to edge like the app menu; other content is inset
   14px (see title(), heading(), inset()). */
.heading { color: @bl_muted; font-size: 12px; font-weight: 600; }
.big, .title { font-size: 14px; font-weight: 600; }
.error { color: @bl_urgent; font-size: 12px; }
separator { background: @bl_border; min-height: 1px; margin: 0; }
entry { background: @bl_surface; color: @bl_fg; border: 1px solid @bl_border; padding: 3px 8px; min-height: 0; }
entry:focus { border-color: @bl_accent; }
.icon { font-family: "Font Awesome 7 Free"; font-weight: 900; color: @bl_muted; min-width: 18px; }
.row.hover .icon { color: @bl_fg; }
levelbar trough { background: @bl_surface2; border: none; padding: 0; min-height: 6px; }
levelbar block { border: none; min-height: 6px; min-width: 1px; }
levelbar block.filled { background: @bl_accent; }
levelbar block.empty { background: transparent; }
levelbar.hot block.filled { background: @bl_urgent; }
scale trough { background: @bl_surface2; min-height: 4px; border: none; }
scale highlight { background: @bl_accent; border: none; }
scale slider { background: @bl_fg; min-width: 12px; min-height: 12px; margin: -5px 0; border: none; }
/* list rows (every panel): see menu_row().
   hover / open (app-menu category showing its apps) = lighter background + blue stripe on the left;
   current (default device, connected network, running preset) = blue stripe only */
.row { color: @bl_fg; background: transparent; }
.row.hover, .row.open { background: @bl_surface2; box-shadow: inset 2px 0 @bl_accent; }
.row.current { box-shadow: inset 2px 0 @bl_accent; }
.row.hover.current { background: @bl_surface2; }
.row .muted { color: @bl_muted; }
button { background: @bl_surface; color: @bl_fg; border: 1px solid @bl_border; padding: 1px 10px; min-height: 0; font-size: 12px; }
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


_loaded_css = set()
STANDALONE = True   # popupd sets False: closing a popup must not end the process
CURRENT = None      # the open Popup (one at a time)


def load_css(extra=""):
    if extra in _loaded_css:
        return
    _loaded_css.add(extra)
    colors = os.path.expanduser("~/.config/theme/colors.css")
    prov = Gtk.CssProvider()
    prov.load_from_data((BASE_CSS.replace("COLORS", colors) + extra).encode())
    Gtk.StyleContext.add_provider_for_screen(
        Gdk.Screen.get_default(), prov, Gtk.STYLE_PROVIDER_PRIORITY_USER + 1)


def cursor():
    """Pointer position relative to the monitor under it: (gdk_monitor, local_x) or (None, None)."""
    try:
        c = json.loads(subprocess.run(["mmsg", "get", "cursorpos"], capture_output=True, text=True).stdout)
        m = json.loads(subprocess.run(["mmsg", "get", "monitor", c["monitor"]],
                                      capture_output=True, text=True).stdout)
    except (OSError, ValueError, KeyError, TypeError):
        return None, None
    display = Gdk.Display.get_default()
    for i in range(display.get_n_monitors()):
        mon = display.get_monitor(i)
        g = mon.get_geometry()
        if g.x == m.get("x") and g.y == m.get("y"):
            return mon, c["x"] - g.x
    return None, None


def label(text="", *classes, xalign=0.0):
    w = Gtk.Label(label=text, xalign=xalign)
    for c in classes:
        w.get_style_context().add_class(c)
    return w


class Popup:
    """Overlay window with `panel` at the top: corner="left"/"right", "cursor" =
    horizontally centered under the mouse (i.e. under the bar item that was clicked),
    or "top" = top center of the monitor under the mouse (e.g. the screenshot chooser)."""

    def __init__(self, name, panel, corner="right", css=""):
        global CURRENT
        self.name = name
        self.closed = False
        CURRENT = self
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
        backdrop.connect("button-press-event", lambda *_: self.close())
        holder = Gtk.EventBox()  # swallows clicks inside the panel so they don't close it
        holder.connect("button-press-event", lambda *_: True)
        frame = Gtk.Box()  # the bordered box; the panel's own margins become inner padding
        frame.get_style_context().add_class("panel")
        frame.add(panel)
        holder.add(frame)
        holder.set_halign({"right": Gtk.Align.END, "top": Gtk.Align.CENTER}.get(corner, Gtk.Align.START))
        holder.set_valign(Gtk.Align.START)
        if corner == "top":
            mon, _x = cursor()
            if mon is not None:
                GtkLayerShell.set_monitor(win, mon)
            holder.set_margin_top(8)
        if corner == "cursor":
            mon, x = cursor()
            if mon is not None:
                GtkLayerShell.set_monitor(win, mon)
                width = mon.get_geometry().width

                def place(w):
                    holder.set_margin_start(int(max(6, min(x - w / 2, width - w - 6))))

                # Place before the first frame using the natural width (no jump from the left edge);
                # stay invisible until the real allocation confirms the position.
                frame.show_all()
                place(frame.get_preferred_width()[1])
                holder.set_opacity(0)

                def settle(*_):
                    w = frame.get_allocated_width()
                    if w > 1:
                        place(w)
                        holder.set_opacity(1)
                    return False
                frame.connect("size-allocate", lambda *_: GLib.idle_add(settle) and False)
        backdrop.add(holder)
        win.add(backdrop)

        win.connect("key-press-event", lambda _w, e: e.keyval == Gdk.KEY_Escape and self.close())
        win.connect("destroy", lambda *_: self.close())

    def close(self, *_):
        global CURRENT
        if self.closed:
            return False
        self.closed = True
        if CURRENT is self:
            CURRENT = None
        self.win.destroy()
        if STANDALONE:
            release()
            Gtk.main_quit()
        return False

    quit = close

    def show(self):
        self.win.show_all()


def close_current(*_):
    if CURRENT is not None:
        CURRENT.close()
    return False


def every(ms, fn, owner):
    """Like GLib.timeout_add(ms, fn) but stops once `owner` (a widget of the popup) is destroyed."""
    alive = [True]
    owner.connect("destroy", lambda *_: alive.__setitem__(0, False))
    GLib.timeout_add(ms, lambda: alive[0] and bool(fn()))


def standalone(name, create, arg=None):
    """Run one popup as its own process (toggle via pidfile)."""
    if not claim(name):
        return
    panel, corner, css = create(arg)
    p = Popup(name, panel, corner=corner, css=css)
    GLib.unix_signal_add(GLib.PRIORITY_DEFAULT, signal.SIGTERM, p.close)
    p.show()
    Gtk.main()


def menu_row(text, lead=None, trail=None, on_click=None, *, after=None, muted=False,
             current=False, max_chars=None, on_right_click=None):
    """One list line, the same everywhere: [lead] text [after] ... [trail].
    Hover = background + blue stripe; current=True = stripe only. Mouse only (an EventBox takes
    no keyboard focus, so a stray Enter can't trigger it). on_click(row) on left click,
    on_right_click(row) on right click. trail may be a widget or a string (shown muted)."""
    ev = Gtk.EventBox()
    ctx = ev.get_style_context()
    ctx.add_class("row")
    if current:
        ctx.add_class("current")
    box = Gtk.Box(spacing=32)
    # GTK3 event boxes ignore CSS padding: use margins
    box.set_margin_top(7)
    box.set_margin_bottom(7)
    box.set_margin_start(14)
    box.set_margin_end(12)
    if lead is not None:
        box.pack_start(lead, False, False, 0)
        box.set_spacing(10)
    text_label = label(text, "muted" if muted else "")
    if max_chars:
        text_label.set_ellipsize(3)  # END
        text_label.set_max_width_chars(max_chars)
    if after is None:
        box.pack_start(text_label, True, True, 0)
    else:  # small widget right after the text (e.g. Wi-Fi lock), not pushed to the far side
        tight = Gtk.Box(spacing=6)
        tight.pack_start(text_label, False, False, 0)
        tight.pack_start(after, False, False, 0)
        box.pack_start(tight, True, True, 0)
    if isinstance(trail, str):
        trail = label(trail, "muted", xalign=1.0)
    if trail is not None:
        box.pack_end(trail, False, False, 0)
    ev.add(box)
    # GtkEventBox never gets the CSS :hover state: track the pointer ourselves
    ev.connect("enter-notify-event", lambda *_: ctx.add_class("hover"))
    ev.connect("leave-notify-event", lambda _w, e: e.detail != Gdk.NotifyType.INFERIOR and ctx.remove_class("hover"))

    def release(w, e):
        # Only swallow the click when this row handles it: callers may connect their own
        # button handlers (the app menu launches apps that way).
        if e.button == 1 and on_click:
            on_click(w)
            return True
        if e.button == 3 and on_right_click:
            on_right_click(w)
            return True
        return False
    ev.connect("button-release-event", release)
    return ev


def inset(widget, top=4, bottom=4):
    """Non-row content (sliders, entries, notes) gets the same side inset as row text."""
    widget.set_margin_start(14)
    widget.set_margin_end(12)
    widget.set_margin_top(top)
    widget.set_margin_bottom(bottom)
    return widget


def title(text, *right):
    """Panel title line (+ optional widgets on the right, e.g. an On/Off toggle)."""
    box = Gtk.Box(spacing=8)
    box.pack_start(label(text, "title"), True, True, 0)
    for w in reversed(right):
        box.pack_end(w, False, False, 0)
    return inset(box, 10, 6)


def heading(text, *right):
    """Section heading (small, muted) + optional widgets on the right."""
    box = Gtk.Box(spacing=8)
    box.pack_start(label(text, "heading"), True, True, 0)
    for w in reversed(right):
        box.pack_end(w, False, False, 0)
    return inset(box, 10, 4)


def note(text, *classes):
    """Inset one-line text (e.g. "Bluetooth is off", errors)."""
    return inset(label(text, *(classes or ("muted",))), 4, 6)


def panel_box(width=None):
    """Vertical box for a panel: no outer padding (rows go edge to edge)."""
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
    box.set_margin_bottom(4)
    if width:
        box.set_size_request(width, -1)
    return box


def pad(widget, top=12, side=14):
    widget.set_margin_top(top)
    widget.set_margin_bottom(top)
    widget.set_margin_start(side)
    widget.set_margin_end(side)
    return widget
