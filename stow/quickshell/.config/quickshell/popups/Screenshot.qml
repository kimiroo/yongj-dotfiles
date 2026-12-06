// Screenshot chooser (Super+Shift+S): top center of the screen under the mouse.
// Region / Window / Monitor / All screens — click or press R W M A. Copies + saves (~/.config/screenshot).
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components

ColumnLayout {
    id: p
    property string arg: ""
    property string corner: "top"
    signal done()
    spacing: 0
    property int panelWidth: 200

    readonly property var modes: [
        ["region", "Region", "", "R"], ["window", "Window", "", "W"],
        ["monitor", "Monitor", "", "M"], ["all", "All screens", "", "A"],
    ]
    function take(mode) {
        p.done();
        // short delay: let the panel disappear before grim/slurp start
        Quickshell.execDetached([Quickshell.env("HOME") + "/.config/screenshot/screenshot", mode, "--save", "--delay", "0.2"]);
    }
    focus: true
    Keys.onPressed: e => {
        const m = p.modes.find(x => x[3] === e.text.toUpperCase());
        if (m) { p.take(m[0]); e.accepted = true; }
    }
    Repeater {
        model: p.modes
        MenuRow {
            required property var modelData
            text: modelData[1]
            glyph: modelData[2]
            trail: modelData[3]
            trailMono: true
            onClicked: p.take(modelData[0])
        }
    }
}
