// Menu of a tray icon (StatusNotifierItem / DBusMenu), drawn like the other menus instead of the app's
// own (Qt/GTK) menu. arg = the item's id. A submenu opens as its own box beside the row (like the app menu).
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import qs
import qs.components

Item {
    id: menu
    property string arg: ""
    property string corner: "cursor"
    property bool ownFrame: true
    property real maxHeight: 1000
    signal done()

    readonly property var item: SystemTray.items.values.find(i => i.id === arg) ?? null
    property var subEntry: null      // entry whose submenu is open
    property real subY: 0

    // DBusMenu labels mark the access key with "_" ("__" = a real underscore)
    function label(t) { return (t || "").replace(/__/g, "\u0000").replace(/_/g, "").replace(/\u0000/g, "_"); }

    implicitWidth: main.width + (sub.visible ? sub.width - 1 : 0)
    implicitHeight: Math.max(main.height, sub.visible ? sub.y + sub.height : 0)

    QsMenuOpener { id: top; menu: menu.item?.menu ?? null }
    QsMenuOpener { id: child; menu: menu.subEntry }

    component Entries: ColumnLayout {
        id: list
        property var entries: []
        property bool isSub: false
        spacing: 0
        Repeater {
            model: list.entries
            Loader {
                id: ld
                required property var modelData
                Layout.fillWidth: true
                sourceComponent: modelData.isSeparator ? sepC : rowC
                Component { id: sepC; Sep {} }
                Component {
                    id: rowC
                    MenuRow {
                        readonly property var e: ld.modelData
                        text: menu.label(e.text)
                        iconSource: e.icon ?? ""
                        glyph: e.buttonType !== QsMenuButtonType.None && e.checkState === Qt.Checked ? "" : ""
                        glyphSlot: e.buttonType !== QsMenuButtonType.None
                        muted: !e.enabled
                        trail: e.hasChildren ? "›" : ""
                        open: !list.isSub && menu.subEntry === e
                        maxTextWidth: 300
                        onHoveredChanged: {
                            if (!hovered || list.isSub) return;
                            if (e.hasChildren && e.enabled) { menu.subEntry = e; menu.subY = mapToItem(menu, 0, 0).y; }
                            else menu.subEntry = null;
                        }
                        onClicked: {
                            if (!e.enabled || e.hasChildren) return;
                            e.triggered();
                            menu.done();
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: main
        width: Math.max(200, mainList.implicitWidth + 2)
        height: mainList.implicitHeight + 12
        color: Theme.bgGlass
        border.width: 1; border.color: Theme.border
        MouseArea { anchors.fill: parent }
        Entries { id: mainList; x: 1; y: 6; width: parent.width - 2; entries: top.children.values }
        Note { visible: menu.item === null; x: 1; y: 6; text: "This tray item is gone" }
    }
    Rectangle {
        id: sub
        visible: menu.subEntry !== null && child.children.values.length > 0
        x: main.width - 1
        y: Math.max(0, Math.min(menu.subY - 6, menu.maxHeight - height - 4))
        width: Math.max(200, subList.implicitWidth + 2)
        height: subList.implicitHeight + 12
        color: Theme.bgGlass
        border.width: 1; border.color: Theme.border
        MouseArea { anchors.fill: parent }
        Entries { id: subList; x: 1; y: 6; width: parent.width - 2; isSub: true; entries: child.children.values }
    }
}
