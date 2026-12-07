// desktop-baseline palette for Quickshell (hex copied from ~/.config/theme/colors.css; keep in sync).
// Square, flat, one accent (NixOS blue). Same metrics as the old GTK popups (shell-popups, removed 12-07).
pragma Singleton
import Quickshell
import QtQuick

Singleton {
    readonly property color bg: "#14161a"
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
    // icons: Phosphor (Fill), Fedora package texlive-phosphoricons, loaded from its file (the TeX font folder is
    // not in fontconfig). Codepoints: names in .../tex/latex/phosphoricons/phosphoricons-mapping.def
    // (the bar's ones: README). PHOSPHOR_FONT overrides the file (tests).
    readonly property string icons: phosphor.name
    readonly property int iconSize: 16   // list rows; the bar uses the same
    property FontLoader phosphor: FontLoader {
        source: "file://" + (Quickshell.env("PHOSPHOR_FONT")
            || "/usr/share/texlive/texmf-dist/fonts/truetype/public/phosphoricons/Phosphor-Fill.ttf")
    }
    readonly property int size: 14       // rows, titles
    readonly property int small: 12      // headings, buttons, notes

    // row metrics: text inset 14 left / 12 right, 7 top/bottom
    readonly property int padL: 14
    readonly property int padR: 12
    readonly property int rowH: 34
}
