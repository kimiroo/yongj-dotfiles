// Keyboard power menu (Super+Shift+Escape): top center under the bar (like the screenshot chooser), the selection starts on Lock (the harmless one).
// Up/Down or K/J, Enter = do it; or the underlined letter at once: L lock, E log out, S suspend,
// H hibernate, R reboot, P power off. Esc closes. Same actions as the bar's power button
// (popups/Power.qml, mouse only), through ~/.config/power/power; only what this machine can do.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs
import qs.components

ColumnLayout {
    id: p
    property string arg: ""
    property string corner: "top"
    property bool loaded: false
    signal done()
    spacing: 0
    property int panelWidth: 260

    readonly property string power: Quickshell.env("HOME") + "/.config/power/power"
    property var caps: ({})
    // [action, label, glyph, capability (null = always), danger, key]
    readonly property var all: [
        ["lock", "Lock", "", null, false, "L"],
        ["logout", "Log out", "", null, false, "E"],
        ["suspend", "Suspend", "", "Suspend", false, "S"],
        ["hibernate", "Hibernate", "", "Hibernate", false, "H"],
        ["reboot", "Reboot", "", "Reboot", true, "R"],
        ["poweroff", "Power off", "", "PowerOff", true, "P"],
    ]
    readonly property var rows: all.filter(x => x[3] === null || caps[x[3]] === "yes")
    property int sel: 0

    FileView {
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/power-caps"
        printErrors: false
        onLoaded: {
            const c = {};
            for (const l of text().split("\n")) { const kv = l.split("="); if (kv.length === 2) c[kv[0]] = kv[1].trim(); }
            p.caps = c;
            p.loaded = true;
        }
        onLoadFailed: p.loaded = true
    }
    function run(r) { if (!r) return; done(); Quickshell.execDetached([power, r[0]]); }

    focus: true
    Keys.onPressed: e => {
        const k = e.text.toUpperCase();
        const hit = rows.find(r => r[5] === k);
        if (e.key === Qt.Key_Down || e.key === Qt.Key_J || e.key === Qt.Key_Tab) sel = (sel + 1) % rows.length;
        else if (e.key === Qt.Key_Up || e.key === Qt.Key_K || e.key === Qt.Key_Backtab) sel = (sel + rows.length - 1) % rows.length;
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) run(rows[sel]);
        else if (hit) run(hit);
        else return;
        e.accepted = true;
    }

    Item { implicitHeight: 6 }
    Repeater {
        model: p.rows
        MenuRow {
            required property var modelData
            required property int index
            Layout.fillWidth: true
            implicitHeight: Theme.rowH
            text: modelData[1]
            glyph: modelData[2]
            danger: modelData[4]
            trail: modelData[5]
            trailMono: true
            keyHighlight: index === p.sel
            onClicked: p.run(modelData)
        }
    }
    Item { implicitHeight: 6 }
}
