// desktop-baseline palette for Quickshell (hex copied from ~/.config/theme/colors.css; keep in sync).
// Square, flat, one accent (NixOS blue). Same metrics as the old GTK popups (shell-popups, removed 12-07).
pragma Singleton
import Quickshell
import QtQuick

Singleton {
    readonly property color bg: "#14161a"
    // popups, menus and toasts are solid (12-07: see-through + Mango's live blur flickered on every hover and
    // was hard to read; other apps' menus, e.g. Steam, are solid too). Only the top bar is see-through.
    // the top bar: a step lighter (surface) and see-through, over its own blurred wallpaper (BarBackdrop.qml)
    readonly property real barGlass: 0.4
    readonly property color barBg: Qt.rgba(surface.r, surface.g, surface.b, barGlass)
    readonly property color surface: "#1c1f25"
    readonly property color surface2: "#252a33"
    readonly property color border: "#2e333d"
    // notification toasts float over windows: a clearly lighter box + border (Quickshell only, not in colors.css)
    readonly property color toastBg: "#333944"
    readonly property color toastHover: "#3b4250"
    readonly property color borderHi: "#5a6272"
    // text is brighter than colors.css (fg #dfe3ea, muted #8a919e): on see-through popups over light windows
    // the gray text was hard to read (12-07)
    readonly property color fg: "#f2f4f8"
    readonly property color muted: "#b4bac6"
    readonly property color accent: "#7ebae4"
    readonly property color accent2: "#5277c3"
    readonly property color urgent: "#e06c75"

    readonly property string font: "Pretendard JP Variable"
    readonly property string mono: "CodexMono EA Nerd"
    readonly property string icons: "Font Awesome 7 Free"
    readonly property int size: 14       // rows, titles
    readonly property int small: 12      // headings, buttons, notes

    // row metrics: text inset 14 left / 12 right, 7 top/bottom
    readonly property int padL: 14
    readonly property int padR: 12
    readonly property int rowH: 34
    // inline action strips under a row (components/ActionRow.qml): control height, padding above/below
    readonly property int ctlH: 26
    readonly property int actPad: 5
}
