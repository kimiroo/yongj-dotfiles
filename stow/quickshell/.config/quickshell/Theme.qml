// desktop-baseline palette for Quickshell (hex copied from ~/.config/theme/colors.css; keep in sync).
// Square, flat, one accent (NixOS blue). Same metrics as the old GTK popups (shell-popups, removed 12-07).
pragma Singleton
import Quickshell
import QtQuick

Singleton {
    readonly property color bg: "#14161a"
    // see-through shell: the bar, popups and menus use bg at this opacity, Mango blurs what is behind
    // (blur_layer=1 in stow/mango). Same feel as the terminal (Ghostty background-opacity 0.5)
    readonly property real glass: 0.42   // 0.5: almost black over the dark terminal; 0.35: text hard to read over white
    readonly property color bgGlass: Qt.rgba(bg.r, bg.g, bg.b, glass)
    // the top bar on its own: a step lighter (surface) and more see-through than popups
    readonly property real barGlass: 0.4
    readonly property color barBg: Qt.rgba(surface.r, surface.g, surface.b, barGlass)
    // inner boxes (buttons, fields, number boxes, bar tracks, hover rows) are see-through too, so a popup
    // stays one sheet of glass (hex = colors.css; the alpha is Quickshell only). barBg uses only the rgb
    readonly property real innerGlass: 0.7
    readonly property color surface: Qt.rgba(0x1c / 255, 0x1f / 255, 0x25 / 255, innerGlass)   // #1c1f25
    readonly property color surface2: Qt.rgba(0x25 / 255, 0x2a / 255, 0x33 / 255, innerGlass)  // #252a33
    // solid surface: for small windows Mango does not blur (bar tooltips are popups of the bar, not layers)
    readonly property color surfaceSolid: "#1c1f25"
    readonly property color border: "#2e333d"
    // notification toasts float over windows: a clearly lighter box + border (Quickshell only, not in colors.css);
    // see-through like the rest (Mango blurs behind), but less, as they sit on top of anything
    readonly property real toastGlass: 0.8
    readonly property color toastBg: Qt.rgba(0x33 / 255, 0x39 / 255, 0x44 / 255, toastGlass)   // #333944
    readonly property color toastHover: Qt.rgba(0x3b / 255, 0x42 / 255, 0x50 / 255, toastGlass) // #3b4250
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
