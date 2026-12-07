// Power (bar button, top-right): Lock, Log out | Suspend, Hibernate | Reboot, Power off.
// The list (and which ones this machine can do) is PowerActions.qml, shared with the launcher etc.
// Mouse only: a stray Enter while the popup holds the keyboard must not power off. Esc closes.
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components

ColumnLayout {
    id: p
    property string arg: ""
    property string corner: "right"
    signal done()
    spacing: 0
    property int panelWidth: 180

    // separators between groups; only what this machine can do (PowerActions.qml)
    readonly property var rows: {
        const r = [];
        for (const a of PowerActions.available) {
            if (r.length && r[r.length - 1].group !== a.group) r.push(null);
            r.push(a);
        }
        return r;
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
                    text: modelData.label
                    glyph: modelData.glyph
                    danger: modelData.danger
                    onClicked: { p.done(); PowerActions.run(modelData.id); }
                }
            }
        }
    }
}
