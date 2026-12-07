// Power (bar button, top-right): Lock, Log out | Suspend, Hibernate | Reboot, Power off.
// Only actions this machine can do (~/.config/power/power init writes $XDG_RUNTIME_DIR/power-caps).
// Mouse only: a stray Enter while the popup holds the keyboard must not power off. Esc closes.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs
import qs.components

ColumnLayout {
    id: p
    property string arg: ""
    property string corner: "right"
    signal done()
    spacing: 0
    property int panelWidth: 180

    readonly property string power: Quickshell.env("HOME") + "/.config/power/power"
    property var caps: ({})
    property bool loaded: false
    // [action, label, glyph, capability (null = always), danger]; null = separator
    readonly property var all: [
        ["lock", "Lock", "", null, false],
        ["logout", "Log out", "", null, false],
        null,
        ["suspend", "Suspend", "", "Suspend", false],
        ["hibernate", "Hibernate", "", "Hibernate", false],
        null,
        ["reboot", "Reboot", "", "Reboot", true],
        ["poweroff", "Power off", "", "PowerOff", true],
    ]
    readonly property var rows: {
        const r = all.filter(x => x === null || x[3] === null || caps[x[3]] === "yes");
        // drop separators that would be doubled or at the edges
        return r.filter((x, i) => x !== null || (i > 0 && i < r.length - 1 && r[i + 1] !== null));
    }

    FileView {
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/power-caps"
        onLoaded: {
            const c = {};
            for (const l of text().split("\n")) { const kv = l.split("="); if (kv.length === 2) c[kv[0]] = kv[1].trim(); }
            p.caps = c;
            p.loaded = true;
        }
    }

    Repeater {
        model: p.rows
        Loader {
            required property var modelData
            Layout.fillWidth: true
            sourceComponent: modelData === null ? sep : row
            Component { id: sep; Sep {} }
            Component {
                id: row
                MenuRow {
                    text: modelData[1]
                    glyph: modelData[2]
                    danger: modelData[4]
                    onClicked: { p.done(); Quickshell.execDetached([p.power, modelData[0]]); }
                }
            }
        }
    }
}
