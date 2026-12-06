// App menu (top-left, under the bar), MATE / context-menu style: a menu of categories; hovering one
// opens its apps as a separate menu right next to it (top aligned with that row). No animation.
// Typing searches every app (the results replace the categories). Keys: Up/Down, Right/Enter = into the
// submenu, Left = back, Enter = launch. `open app-menu <Category>` opens with that submenu shown.
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components

Item {
    id: menu
    property string arg: ""
    property string corner: "left"
    property bool ownFrame: true
    property real maxHeight: 1000       // set by the host: the popup window height
    signal done()

    // freedesktop main category -> label; order = menu order
    readonly property var categories: [
        ["Utility", "Accessories"], ["Development", "Development"], ["Education", "Education"],
        ["Game", "Games"], ["Graphics", "Graphics"], ["Network", "Internet"], ["Office", "Office"],
        ["AudioVideo", "Sound & Video"], ["Science", "Science"], ["Settings", "Settings"],
        ["System", "System"], ["Other", "Other"]
    ]
    readonly property var aliases: ({ "Audio": "AudioVideo", "Video": "AudioVideo" })

    readonly property string query: search.text.trim().toLowerCase()
    property int openIndex: -1      // main-menu row whose submenu is shown
    readonly property string openCat: query === "" ? (mainItems[openIndex]?.key ?? "") : ""
    // y of that row (the submenu's first row lines up with it); follows layout changes
    readonly property real subRowY: openIndex >= 0 && mainRep.count > openIndex && mainRep.itemAt(openIndex)
        ? mainRep.itemAt(openIndex).y + mainCol.y : 0
    property int mainSel: -1        // keyboard selection in the main menu
    property int subSel: -1         // keyboard selection in the submenu
    property bool inSub: false      // keyboard is in the submenu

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
    // main menu: categories, or search results (apps)
    readonly property var mainItems: query !== ""
        ? apps.filter(e => (e.name + " " + e.genericName + " " + e.keywords).toLowerCase().includes(query))
              .map(e => ({ kind: "app", entry: e }))
        : categories.filter(c => groups[c[0]]).map(c => ({ kind: "cat", key: c[0], label: c[1] }))
    readonly property var subItems: query === "" && openCat !== "" ? (groups[openCat] || []) : []

    onQueryChanged: { openIndex = -1; inSub = false; mainSel = query !== "" ? 0 : -1; }
    onArgChanged: if (arg !== "") Qt.callLater(() => { const i = mainItems.findIndex(x => x.key === arg); if (i >= 0) openAt(i); })

    function openAt(i) {
        const it = mainItems[i];
        if (!it || it.kind !== "cat") return;
        openIndex = i;
        subSel = -1;
        subList.positionViewAtBeginning();
    }
    function launch(entry) { entry.execute(); done(); }
    // app icon, or none (blank space) when Qt's icon theme has no such icon: a missing icon would be drawn
    // as a pink/black checker board (e.g. the power entries use Adwaita names that only exist as -symbolic)
    function icon(name) { return Quickshell.iconPath(name, true); }

    // hover: switch submenus at once, except while the pointer is heading right toward the open submenu
    // (moving diagonally into it across other categories): then wait a moment, and switch if it stops there
    // ("menu aim"). Was a fixed 120 ms pause on every row, which felt sluggish when sliding down the list.
    Timer { id: hoverDelay; interval: 150; property int index: -1; onTriggered: menu.openAt(index) }
    property int hoverIndex: -1       // main-menu row under the pointer (-1 none)
    property real px: 0; property real py: 0     // pointer in the main box, last two positions
    property real ppx: 0; property real ppy: 0
    function trackPointer(x, y) { ppx = px; ppy = py; px = x; py = y; }
    function headingToSub() {
        const dx = px - ppx, dy = py - ppy;
        return sub.visible && dx > 0 && Math.abs(dy) < dx * 2;
    }

    implicitWidth: main.width + (sub.visible ? sub.width - 1 : 0)
    implicitHeight: Math.max(main.height, sub.visible ? sub.y + sub.height : 0)

    Keys.onPressed: e => {
        const n = inSub ? subItems.length : mainItems.length;
        if (e.key === Qt.Key_Down || e.key === Qt.Key_Up) {
            const d = e.key === Qt.Key_Down ? 1 : -1;
            if (inSub) { subSel = Math.max(0, Math.min(n - 1, subSel + d)); subList.positionViewAtIndex(subSel, ListView.Contain); }
            else {
                mainSel = Math.max(0, Math.min(n - 1, mainSel + d));
                if (mainItems[mainSel].kind === "cat") openAt(mainSel);
            }
        } else if ((e.key === Qt.Key_Right || e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && !inSub
                   && mainItems[mainSel]?.kind === "cat") {
            openAt(mainSel); inSub = true; subSel = 0;
        } else if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter)) {
            const it = inSub ? { entry: subItems[subSel] } : mainItems[mainSel];
            if (it && it.entry) launch(it.entry);
        } else if (e.key === Qt.Key_Left && inSub) {
            inSub = false; subSel = -1;
        } else return;
        e.accepted = true;
    }

    // ---- main menu ----
    Rectangle {
        id: main
        width: 240
        height: mainCol.implicitHeight + 2
        color: Theme.bg
        border.width: 1
        border.color: Theme.border
        MouseArea { anchors.fill: parent }   // clicks on the menu never close it
        // follows the pointer for headingToSub(); a handler sees it even over the rows' own MouseAreas
        HoverHandler {
            onPointChanged: menu.trackPointer(point.position.x, point.position.y)
            onHoveredChanged: if (!hovered) menu.hoverIndex = -1
        }
        ColumnLayout {
            id: mainCol
            x: 1; y: 1
            width: parent.width - 2
            spacing: 0
            Field {
                id: search
                placeholder: "Search apps"
                Layout.margins: 8
                Layout.bottomMargin: 4
                input.focus: true
                input.Keys.forwardTo: [menu]
            }
            Repeater {
                id: mainRep
                model: menu.mainItems
                MenuRow {
                    required property var modelData
                    required property int index
                    text: modelData.kind === "app" ? modelData.entry.name : modelData.label
                    iconSource: modelData.kind === "app" ? menu.icon(modelData.entry.icon) : ""
                    iconSlot: modelData.kind === "app"
                    maxTextWidth: 180
                    trail: modelData.kind === "cat" ? "›" : ""
                    // the open category is lit only while no other row is hovered (the hovered row lights at once)
                    open: modelData.kind === "cat" && menu.openCat === modelData.key
                          && (menu.hoverIndex === -1 || menu.hoverIndex === index)
                    keyHighlight: !menu.inSub && index === menu.mainSel
                    onHoveredChanged: {
                        // leaving a row only cancels a switch to that row (entering the next row can come first)
                        if (!hovered) {
                            if (hoverDelay.index === index) hoverDelay.stop();
                            if (menu.hoverIndex === index) menu.hoverIndex = -1;
                            return;
                        }
                        menu.hoverIndex = index;
                        menu.inSub = false;
                        menu.mainSel = index;
                        if (modelData.kind !== "cat") return;
                        if (menu.openCat === "" || !menu.headingToSub()) { hoverDelay.stop(); menu.openAt(index); }
                        else { hoverDelay.index = index; hoverDelay.restart(); }
                    }
                    onClicked: modelData.kind === "app" ? menu.launch(modelData.entry) : menu.openAt(index)
                }
            }
            Note { visible: menu.mainItems.length === 0; text: "No apps found" }
            Item { implicitHeight: 4 }
        }
    }

    // ---- submenu (apps of the hovered category), its own box right of the main menu ----
    Rectangle {
        id: sub
        visible: menu.subItems.length > 0
        x: main.width - 1
        // top row lines up with the category row; pushed up if it would run off the screen
        y: Math.max(0, Math.min(menu.subRowY - 5, menu.maxHeight - height - 4))
        width: 260
        height: subList.height + 10
        color: Theme.bg
        border.width: 1
        border.color: Theme.border
        MouseArea { anchors.fill: parent; hoverEnabled: true; onEntered: hoverDelay.stop() }
        ListView {
            id: subList
            x: 1; y: 5
            width: parent.width - 2
            height: Math.min(contentHeight, menu.maxHeight - 16)
            clip: true
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            model: menu.subItems
            delegate: MenuRow {
                required property var modelData
                required property int index
                width: subList.width
                text: modelData.name
                iconSource: menu.icon(modelData.icon)
                iconSlot: true
                maxTextWidth: 200
                keyHighlight: menu.inSub && index === menu.subSel
                onHoveredChanged: if (hovered) { hoverDelay.stop(); menu.inSub = true; menu.subSel = index; }
                onClicked: menu.launch(modelData)
            }
        }
    }
}
