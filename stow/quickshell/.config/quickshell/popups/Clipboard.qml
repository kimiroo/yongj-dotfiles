// Clipboard history (Super+V; replaces cliphist-paste's fuzzel list), like Windows Win+V: centered list of
// what was copied (cliphist), newest first, pinned entries on top; type to filter. Enter / click = paste into
// the window you were in (scripts/clip; shell.qml gives that window the focus back), Shift+Enter = copy only,
// Ctrl+P / the pin button = pin or unpin, Delete / right-click = remove. "Clear" empties the history; pins
// stay (they are copies kept by scripts/clip, so they also outlive cliphist's limit).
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
    readonly property bool loaded: histLoaded && pinsLoaded
    signal done()
    spacing: 0
    property int panelWidth: 600
    readonly property int visibleRows: 10
    readonly property string clip: Quickshell.env("HOME") + "/.config/quickshell/scripts/clip"

    // entries: { pin: true, id, label } | { pin: false, line ("<cliphist id>\t<preview>"), label }
    property var history: []
    property var pins: []
    property bool histLoaded: false
    property bool pinsLoaded: false
    // a pinned text that is also in the history shows once (as the pin)
    readonly property var entries: {
        const pinned = new Set(pins.map(x => x.label));
        return pins.concat(history.filter(x => !pinned.has(x.label)));
    }
    readonly property string query: search.text.trim().toLowerCase()
    readonly property var shown: query === "" ? entries : entries.filter(x => x.label.toLowerCase().includes(query))
    property int sel: 0
    onQueryChanged: { sel = 0; list.positionViewAtBeginning(); }
    function clampSel() { sel = Math.min(sel, Math.max(0, shown.length - 1)); }

    Process {
        id: lister
        running: true
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                p.history = text.split("\n").filter(l => l.includes("\t")).slice(0, 500)
                    .map(l => ({ pin: false, line: l, label: l.slice(l.indexOf("\t") + 1) }));
                p.clampSel();
                p.histLoaded = true;
            }
        }
    }
    Process {
        id: pinLister
        running: true
        command: [p.clip, "pins"]
        stdout: StdioCollector {
            onStreamFinished: {
                p.pins = text.split("\n").filter(l => l.includes("\t"))
                    .map(l => ({ pin: true, id: l.slice(0, l.indexOf("\t")), label: l.slice(l.indexOf("\t") + 1) }));
                p.clampSel();
                p.pinsLoaded = true;
            }
        }
    }
    // after pin/unpin (the script has to finish first)
    Process {
        id: pinRun
        onExited: { pinLister.running = false; pinLister.running = true; }
    }

    function isImage(x) { return /^\[\[ binary data /.test(x.label); }
    function label(x) {
        const m = x.label.match(/^\[\[ binary data (.*) \]\]$/);
        return m ? "Image  " + m[1] : x.label.replace(/\s+/g, " ").trim() || "(blank)";
    }
    function use(x, pasteIt) {
        if (!x) return;
        done();
        Quickshell.execDetached(x.pin ? [clip, pasteIt ? "paste-pin" : "copy-pin", x.id]
                                      : [clip, pasteIt ? "paste" : "copy", x.line]);
    }
    function remove(x) {
        if (!x) return;
        if (x.pin) {
            pins = pins.filter(y => y !== x);
            Quickshell.execDetached([clip, "unpin", x.id]);
        } else {
            history = history.filter(y => y !== x);
            Quickshell.execDetached([clip, "delete", x.line]);
        }
        clampSel();
    }
    function togglePin(x) {
        if (!x || pinRun.running) return;
        if (x.pin) {
            pinRun.command = [clip, "unpin", x.id];
            pins = pins.filter(y => y !== x);    // shows again as a history entry if it is still there
        } else {
            pinRun.command = [clip, "pin", x.line];
        }
        pinRun.running = true;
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
        else if (ctrl && e.key === Qt.Key_P) togglePin(shown[sel]);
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
            enabled: p.history.length > 0
            onClicked: { Quickshell.execDetached([p.clip, "wipe"]); p.history = []; p.clampSel(); }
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
            maxTextWidth: 500
            glyph: p.isImage(modelData) ? "\ue2ca" : ""   // image
            glyphSlot: true
            actionGlyph: "\ue3e2"   // thumbtack
            actionOn: modelData.pin
            keyHighlight: index === p.sel
            onClicked: p.use(modelData, true)
            onRightClicked: p.remove(modelData)
            onActionClicked: p.togglePin(modelData)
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
        text: "Enter paste · Shift+Enter copy · Ctrl+P pin · Del / right-click remove"
        Layout.leftMargin: Theme.padL
        Layout.bottomMargin: 8
        font.family: Theme.font; font.pixelSize: 11
        color: Theme.muted
    }
}
