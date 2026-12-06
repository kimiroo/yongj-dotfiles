// Clipboard history (Super+V; replaces cliphist-paste's fuzzel list), like Windows Win+V: centered list of
// what was copied (cliphist), newest first; type to filter. Enter / click = paste into the window you were
// in (scripts/clip), Shift+Enter = copy only, Delete = remove the entry. "Clear" empties the history.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs
import qs.components

ColumnLayout {
    id: p
    property string arg: ""
    property string corner: "spot"
    property bool loaded: false
    signal done()
    spacing: 0
    property int panelWidth: 600
    readonly property int visibleRows: 10
    readonly property string clip: Quickshell.env("HOME") + "/.config/quickshell/scripts/clip"

    property var entries: []      // cliphist lines: "<id>\t<preview>"
    readonly property string query: search.text.trim().toLowerCase()
    readonly property var shown: query === "" ? entries
        : entries.filter(l => l.slice(l.indexOf("\t") + 1).toLowerCase().includes(query))
    property int sel: 0
    onQueryChanged: { sel = 0; list.positionViewAtBeginning(); }

    Process {
        id: lister
        running: true
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                p.entries = text.split("\n").filter(l => l.includes("\t")).slice(0, 500);
                p.sel = Math.min(p.sel, Math.max(0, p.shown.length - 1));
                p.loaded = true;
            }
        }
    }
    function reload() { lister.running = false; lister.running = true; }

    function isImage(l) { return /^\d+\t\[\[ binary data /.test(l); }
    function label(l) {
        const t = l.slice(l.indexOf("\t") + 1);
        const m = t.match(/^\[\[ binary data (.*) \]\]$/);
        return m ? "Image  " + m[1] : t.replace(/\s+/g, " ").trim() || "(blank)";
    }
    function use(l, pasteIt) {
        if (!l) return;
        done();
        Quickshell.execDetached([clip, pasteIt ? "paste" : "copy", l]);
    }
    function remove(l) {
        if (!l) return;
        entries = entries.filter(x => x !== l);
        sel = Math.min(sel, Math.max(0, shown.length - 1));
        Quickshell.execDetached([clip, "delete", l]);
    }
    function move(d) {
        if (shown.length === 0) return;
        sel = Math.max(0, Math.min(shown.length - 1, sel + d));
        list.positionViewAtIndex(sel, ListView.Contain);
    }

    Keys.onPressed: e => {
        const ctrl = e.modifiers & Qt.ControlModifier;
        if (e.key === Qt.Key_Down || (ctrl && e.key === Qt.Key_J) || (e.key === Qt.Key_Tab && !(e.modifiers & Qt.ShiftModifier))) move(1);
        else if (e.key === Qt.Key_Up || (ctrl && e.key === Qt.Key_K) || e.key === Qt.Key_Backtab) move(-1);
        else if (e.key === Qt.Key_PageDown) move(visibleRows);
        else if (e.key === Qt.Key_PageUp) move(-visibleRows);
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) use(shown[sel], !(e.modifiers & Qt.ShiftModifier));
        else if (e.key === Qt.Key_Delete) remove(shown[sel]);
        else return;
        e.accepted = true;
    }

    RowLayout {
        Layout.margins: 10
        spacing: 8
        Field {
            id: search
            placeholder: "Clipboard history"
            implicitHeight: 36
            input.font.pixelSize: 16
            input.focus: true
            input.Keys.forwardTo: [p]
        }
        Btn {
            text: "Clear"
            enabled: p.entries.length > 0
            onClicked: { Quickshell.execDetached([p.clip, "wipe"]); p.entries = []; }
        }
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(count, p.visibleRows) * Theme.rowH
        Layout.bottomMargin: count > 0 ? 6 : 0
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: p.shown
        delegate: MenuRow {
            required property var modelData
            required property int index
            width: list.width
            text: p.label(modelData)
            maxTextWidth: 520
            glyph: p.isImage(modelData) ? "" : ""
            glyphSlot: true
            keyHighlight: index === p.sel
            onClicked: p.use(modelData, true)
            onRightClicked: p.remove(modelData)
        }
    }

    Note {
        visible: p.loaded && p.shown.length === 0
        text: p.entries.length === 0 ? "Nothing copied yet" : "No matches"
        Layout.margins: 10
        Layout.topMargin: 0
    }
    Text {
        visible: p.shown.length > 0
        text: "Enter paste · Shift+Enter copy · Del / right-click remove"
        Layout.leftMargin: Theme.padL
        Layout.bottomMargin: 8
        font.family: Theme.font; font.pixelSize: 11
        color: Theme.muted
    }
}
