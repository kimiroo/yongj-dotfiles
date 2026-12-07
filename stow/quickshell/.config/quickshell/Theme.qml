// desktop-baseline palette for Quickshell (hex copied from ~/.config/theme/colors.css; keep in sync).
// Square, flat, one accent (NixOS blue). Same metrics as the old GTK popups (shell-popups, removed 12-07).
pragma Singleton
import Quickshell
import QtQuick

Singleton {
    readonly property color bg: "#14161a"
    // see-through shell: the bar, popups and menus use bg at this opacity, Mango blurs what is behind
    // (blur_layer=1 in stow/mango). Same feel as the terminal (Ghostty background-opacity 0.5)
    readonly property real glass: 0.5
    readonly property color bgGlass: Qt.rgba(bg.r, bg.g, bg.b, glass)
    // the top bar on its own: a step lighter (surface) and more see-through than popups
    readonly property real barGlass: 0.4
    readonly property color barBg: Qt.rgba(surface.r, surface.g, surface.b, barGlass)
    readonly property color surface: "#1c1f25"
    readonly property color surface2: "#252a33"
    readonly property color border: "#2e333d"
    // notification toasts float over windows: a clearly lighter box + border (Quickshell only, not in colors.css)
    readonly property color toastBg: "#333944"
    readonly property color borderHi: "#5a6272"
    readonly property color fg: "#dfe3ea"
    readonly property color muted: "#8a919e"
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
