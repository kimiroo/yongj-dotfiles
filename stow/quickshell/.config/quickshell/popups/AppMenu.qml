// App menu (top-left, under the bar), macOS-style: everything inside one rectangle.
// Categories -> click (or Enter / Right) slides in that category's apps, "‹ Category" / Left goes back.
// `open app-menu <Category>` opens that category directly.
// Typing searches every app (name, generic name, keywords). Up/Down + Enter work everywhere.
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components

FocusScope {
    id: menu
    property string arg: ""
    property string corner: "left"
    signal done()

    // freedesktop main category -> label; order = menu order
    readonly property var categories: [
        ["Utility", "Accessories"], ["Development", "Development"], ["Education", "Education"],
        ["Game", "Games"], ["Graphics", "Graphics"], ["Network", "Internet"], ["Office", "Office"],
        ["AudioVideo", "Sound & Video"], ["Science", "Science"], ["Settings", "Settings"],
        ["System", "System"], ["Other", "Other"]
    ]
    readonly property var aliases: ({ "Audio": "AudioVideo", "Video": "AudioVideo" })

    property string category: ""      // "" = category list
    property int sel: 0               // keyboard selection in the current list
    readonly property string query: search.text.trim().toLowerCase()

    function cats(e) {
        const c = e.categories;   // a list (QList<QString>)
        return typeof c === "string" ? c.split(";") : Array.from(c || []);
    }
    function groupOf(e) {
        const keys = categories.map(c => c[0]);
        for (let c of cats(e)) {
            c = aliases[c] || c;
            if (keys.includes(c)) return c;
        }
        return "Other";
    }
    readonly property var apps: DesktopEntries.applications.values
        .filter(e => !e.noDisplay)
        .sort((a, b) => a.name.localeCompare(b.name, undefined, { sensitivity: "base" }))
    readonly property var groups: {
        const g = {};
        for (const e of apps) (g[groupOf(e)] = g[groupOf(e)] || []).push(e);
        return g;
    }
    // what the list shows now: [{kind: "cat"|"app"|"back", ...}]
    readonly property var items: {
        if (query !== "") {
            return apps.filter(e => (e.name + " " + e.genericName + " " + e.keywords).toLowerCase().includes(query))
                       .map(e => ({ kind: "app", entry: e }));
        }
        if (category !== "") {
            const label = categories.find(c => c[0] === category)[1];
            return [{ kind: "back", label: label }].concat((groups[category] || []).map(e => ({ kind: "app", entry: e })));
        }
        return categories.filter(c => groups[c[0]]).map(c => ({ kind: "cat", key: c[0], label: c[1] }));
    }
    onItemsChanged: sel = Math.min(sel, Math.max(0, items.length - 1))

    function show(cat) {
        category = cat;
        sel = cat === "" ? Math.max(0, categories.filter(c => groups[c[0]]).findIndex(c => c[0] === lastCat)) : 1;
        slide.from = cat === "" ? -24 : 24;
        slide.restart();
    }
    property string lastCat: ""
    function activate(i) {
        const it = items[i];
        if (!it) return;
        if (it.kind === "cat") { lastCat = it.key; show(it.key); }
        else if (it.kind === "back") show("");
        else { it.entry.execute(); done(); }
    }

    // arg = a category to open right away (e.g. "Network"), "" = category list
    onArgChanged: if (arg !== "") { lastCat = arg; category = arg; sel = 1; }

    property int panelWidth: 280
    implicitHeight: col.implicitHeight

    Keys.onPressed: e => {
        if (e.key === Qt.Key_Down) { sel = Math.min(sel + 1, items.length - 1); list.positionViewAtIndex(sel, ListView.Contain); }
        else if (e.key === Qt.Key_Up) { sel = Math.max(sel - 1, 0); list.positionViewAtIndex(sel, ListView.Contain); }
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) activate(sel);
        else if (e.key === Qt.Key_Right && query === "" && items[sel] && items[sel].kind === "cat") activate(sel);
        else if ((e.key === Qt.Key_Left || (e.key === Qt.Key_Backspace && search.text === "")) && query === "" && category !== "") show("");
        else return;
        e.accepted = true;
    }

    ColumnLayout {
        id: col
        width: parent.width
        spacing: 0
        Field {
            id: search
            placeholder: "Search apps"
            Layout.margins: 8
            Layout.bottomMargin: 4
            input.focus: true
            onTextChanged: menu.sel = 0
            input.Keys.forwardTo: [menu]
        }
        ListView {
            id: list
            Layout.fillWidth: true
            Layout.bottomMargin: 4
            implicitHeight: Math.min(contentHeight, 640)
            clip: true
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            model: menu.items
            NumberAnimation on x { id: slide; from: 24; to: 0; duration: 120; easing.type: Easing.OutCubic }
            delegate: MenuRow {
                required property var modelData
                required property int index
                width: list.width
                text: modelData.kind === "app" ? modelData.entry.name
                      : modelData.kind === "back" ? modelData.label : modelData.label
                glyph: modelData.kind === "back" ? "" : ""
                iconSource: modelData.kind === "app" ? Quickshell.iconPath(modelData.entry.icon, "application-x-executable") : ""
                trail: modelData.kind === "cat" ? "›" : ""
                muted: modelData.kind === "back"
                keyHighlight: index === menu.sel
                onClicked: menu.activate(index)
            }
        }
        Note { visible: menu.items.length === 0; text: "No apps found" }
    }
}
