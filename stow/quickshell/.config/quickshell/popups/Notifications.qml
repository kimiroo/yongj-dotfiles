// Notification center (bar bell, Super+Shift+N; replaces swaync's panel): every notification kept by
// Notifs.qml, newest first. Header: Do Not Disturb, Clear all. Click a card = its default action.
// Right-click on the bell toggles Do Not Disturb without opening this.
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components

ColumnLayout {
    id: p
    property string arg: ""
    property string corner: "right"
    property real maxHeight: 1000
    signal done()
    spacing: 0
    property int panelWidth: 400

    Heading {
        text: "Notifications"
        title: true
        Btn { text: "Do not disturb"; checkable: true; checked: Notifs.dnd; onClicked: Notifs.setDnd(!Notifs.dnd) }
        Btn { text: "Clear all"; enabled: Notifs.count > 0; onClicked: Notifs.clearAll() }
    }
    Sep {}
    Note {
        visible: Notifs.count === 0
        text: Notifs.dnd ? "No notifications (Do not disturb is on)" : "No notifications"
        Layout.topMargin: 10
        Layout.bottomMargin: 12
    }
    ListView {
        id: lv
        visible: Notifs.count > 0
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, p.maxHeight - 120)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        spacing: 0
        model: Notifs.list
        delegate: ColumnLayout {
            required property var modelData
            required property int index
            width: lv.width
            spacing: 0
            Sep { visible: index > 0 }
            NotifCard {
                notif: modelData
                Layout.fillWidth: true
                onActivated: { Notifs.dismiss(modelData); p.done(); }
                onCloseClicked: Notifs.dismiss(modelData)
            }
        }
    }
}
