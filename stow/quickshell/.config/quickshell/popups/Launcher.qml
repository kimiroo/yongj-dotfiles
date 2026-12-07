// Launcher (Super+Space, replaces fuzzel-spotlight's fuzzel window): centered box, type to find an app,
// Enter = run. Apps you start often come first (counts in ~/.local/state/quickshell/launcher.json).
// Files: start with "f " or "'" -> search the file indexes of ~/.config/fuzzel-spotlight (plocate, kept fresh by
// its timers; `spotlight --search-typed`). Enter = open, Ctrl+Enter = open the folder it is in.
// Keys: Up/Down (also Ctrl+K/J, Tab/Shift+Tab), PageUp/PageDown, Enter, Esc (closes, shell.qml).
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs
import qs.components

ColumnLayout {
    id: l
    property string arg: ""
    property string corner: "spot"
    property bool loaded: false
    signal done()
    spacing: 0
    property int panelWidth: 600

    readonly property string spotlight: Quickshell.env("HOME") + "/.config/fuzzel-spotlight/spotlight"
    readonly property int visibleRows: 9

    // ---- query ----
    readonly property string raw: search.text
    readonly property bool fileMode: /^(f |')/.test(raw)
    readonly property string query: (fileMode ? raw.replace(/^(f |')/, "") : raw).trim().toLowerCase()
    property int sel: 0
    onRawChanged: { sel = 0; list.positionViewAtBeginning(); if (fileMode) fileTimer.restart(); }

    // ---- apps ----
    property var counts: ({})      // desktop id -> times started here
    FileView {
        id: usage
        path: Quickshell.env("HOME") + "/.local/state/quickshell/launcher.json"
        atomicWrites: true
        printErrors: false
        onLoaded: { try { l.counts = JSON.parse(text()) || {}; } catch (e) { l.counts = {}; } l.loaded = true; }
        onLoadFailed: l.loaded = true
    }
    readonly property var apps: DesktopEntries.applications.values.filter(e => !e.noDisplay)

    // lower = better: exact name, name starts with, a word in the name starts with, name contains,
    // generic name / keywords contain, the letters in order ("ffx" -> Firefox)
    function rank(e, q) {
        const n = e.name.toLowerCase();
        if (n === q) return 0;
        if (n.startsWith(q)) return 1;
        if (n.split(/[\s\-_.]+/).some(w => w.startsWith(q))) return 2;
        if (n.includes(q)) return 3;
        const more = (e.genericName + " " + Array.from(e.keywords || []).join(" ") + " " + e.id).toLowerCase();
        if (more.includes(q)) return 4;
        let i = 0;
        for (const c of n) if (c === q[i]) i++;
        return i === q.length ? 5 : -1;
    }
    function used(e) { return counts[e.id] || 0; }
    readonly property var appResults: {
        const q = query;
        const byUse = (a, b) => used(b) - used(a) || a.name.localeCompare(b.name, undefined, { sensitivity: "base" });
        if (q === "") return apps.slice().sort(byUse).map(e => ({ kind: "app", entry: e }));
        return apps.map(e => ({ e, r: rank(e, q) })).filter(x => x.r >= 0)
            .sort((a, b) => a.r - b.r || byUse(a.e, b.e))
            .map(x => ({ kind: "app", entry: x.e }));
    }

    // ---- files ----
    property var fileResults: []
    property bool searching: false
    Timer { id: fileTimer; interval: 150; onTriggered: l.findFiles() }
    function findFiles() {
        if (query === "") { fileResults = []; return; }
        finder.running = false;
        finder.command = [spotlight, "--search-typed"].concat(query.split(/\s+/));
        searching = true;
        finder.running = true;
    }
    Process {
        id: finder
        stdout: StdioCollector {
            onStreamFinished: {
                const home = Quickshell.env("HOME");
                l.fileResults = text.split("\n").filter(x => x.length > 2).slice(0, 200).map(x => {
                    const path = x.slice(2), cut = path.lastIndexOf("/");
                    const dir = path.slice(0, cut) || "/";
                    return { kind: "file", dir: x[0] === "d", path, name: path.slice(cut + 1),
                             where: dir.startsWith(home) ? "~" + dir.slice(home.length) : dir };
                });
                l.searching = false;
            }
        }
    }

    readonly property var results: fileMode ? fileResults : appResults

    // the home index is refreshed when the launcher opens (as fuzzel-spotlight did), so new files are found
    Component.onCompleted: Quickshell.execDetached([spotlight, "--update", "home"])

    function launch(r, folder) {
        if (!r) return;
        if (r.kind === "app") {
            const e = r.entry;
            const c = Object.assign({}, counts);
            c[e.id] = (c[e.id] || 0) + 1;
            counts = c;
            usage.setText(JSON.stringify(c));
            if (e.runInTerminal) Quickshell.execDetached(["ghostty", "-e"].concat(Array.from(e.command)));
            else e.execute();
        } else {
            const target = folder ? r.path.slice(0, r.path.lastIndexOf("/")) || "/" : r.path;
            Quickshell.execDetached(["gio", "open", target]);
        }
        done();
    }
    function move(d) {
        const n = results.length;
        if (n === 0) return;
        sel = Math.max(0, Math.min(n - 1, sel + d));
        list.positionViewAtIndex(sel, ListView.Contain);
    }

    Keys.onPressed: e => {
        const ctrl = e.modifiers & Qt.ControlModifier;
        if (e.key === Qt.Key_Down || (ctrl && e.key === Qt.Key_J) || (e.key === Qt.Key_Tab && !(e.modifiers & Qt.ShiftModifier))) move(1);
        else if (e.key === Qt.Key_Up || (ctrl && e.key === Qt.Key_K) || e.key === Qt.Key_Backtab) move(-1);
        else if (e.key === Qt.Key_PageDown) move(visibleRows);
        else if (e.key === Qt.Key_PageUp) move(-visibleRows);
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) launch(results[sel], ctrl);
        else return;
        e.accepted = true;
    }

    Field {
        id: search
        placeholder: "Search apps, or f / ' for files"
        Layout.margins: 10
        implicitHeight: 36
        input.font.pixelSize: 16
        input.focus: true
        input.Keys.forwardTo: [l]
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(count, l.visibleRows) * Theme.rowH
        Layout.bottomMargin: count > 0 ? 6 : 0
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: l.results
        delegate: MenuRow {
            required property var modelData
            required property int index
            width: list.width
            text: modelData.kind === "app" ? modelData.entry.name : modelData.name
            maxTextWidth: modelData.kind === "app" ? 300 : 280
            iconSource: modelData.kind === "app" ? Quickshell.iconPath(modelData.entry.icon, true) : ""
            iconSlot: modelData.kind === "app"
            glyph: modelData.kind === "file" ? (modelData.dir ? "" : "") : ""
            trail: modelData.kind === "file" ? modelData.where
                   : modelData.entry.genericName !== modelData.entry.name ? (modelData.entry.genericName || "") : ""
            trailMaxWidth: 260
            keyHighlight: index === l.sel
            onClicked: l.launch(modelData, false)
        }
    }

    Note {
        visible: l.results.length === 0 && (l.query !== "" || l.fileMode)
        text: l.fileMode ? (l.query === "" ? "Type a file name" : l.searching ? "Searching…" : "No files found")
                         : "No apps found"
        Layout.margins: 10
        Layout.topMargin: 0
    }
}
