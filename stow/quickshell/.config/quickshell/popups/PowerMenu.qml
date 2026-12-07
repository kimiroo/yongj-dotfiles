// Keyboard power menu (Super+Shift+Escape): top center under the bar (like the screenshot chooser), the selection starts on Lock (the harmless one).
// Up/Down or K/J, Enter = do it; or the underlined letter at once: L lock, E log out, S suspend,
// H hibernate, R reboot, P power off. Esc closes. Same actions as the bar's power button
// (popups/Power.qml, mouse only); the list is PowerActions.qml (only what this machine can do).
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
    property int panelWidth: 260

    readonly property var rows: PowerActions.available      // shared list: PowerActions.qml
    property int sel: 0
    function run(r) { if (!r) return; done(); PowerActions.run(r.id); }

    focus: true
    Keys.onPressed: e => {
        const k = e.text.toUpperCase();
        const hit = rows.find(r => r.key === k);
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
            text: modelData.label
            glyph: modelData.glyph
            danger: modelData.danger
            trail: modelData.key
            trailMono: true
            keyHighlight: index === p.sel
            onClicked: p.run(modelData)
        }
    }
    Item { implicitHeight: 6 }
}
