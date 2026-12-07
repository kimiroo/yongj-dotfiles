// One notification: [icon] app · time ............ [x]
//                   summary (600)
//                   body (up to 4 lines; links/markup as the app sent them)   [image]
//                   [action] [action]
// Click = its default action (if it has one), then onActivated. x = dismiss. Critical: red stripe on the left.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs

Rectangle {
    id: c
    required property var notif
    property bool toast: false
    signal activated()
    signal closeClicked()
    implicitHeight: lay.implicitHeight + 20
    // toasts float over windows: a lighter box with a visible border; in the center it is a plain row
    color: toast ? (hover.hovered ? "#3b4250" : Theme.toastBg) : hover.hovered ? Theme.surface : Theme.bg
    border.width: toast ? 1 : 0
    border.color: Theme.borderHi

    // the picture (if any) is in, so the height is final (Toasts.qml shows a toast only then)
    readonly property bool settled: pic.source == "" || pic.status !== Image.Loading
    readonly property bool critical: notif?.urgency === NotificationUrgency.Critical
    readonly property string icon: {
        const i = notif?.appIcon ?? "";
        if (i.startsWith("/") ) return "file://" + i;
        if (i.includes("://")) return i;
        if (i !== "") return Quickshell.iconPath(i, true);
        const d = notif?.desktopEntry ?? "";
        const e = d !== "" ? DesktopEntries.byId(d) : null;
        return e ? Quickshell.iconPath(e.icon, true) : "";
    }

    HoverHandler { id: hover }
    Rectangle { visible: c.critical; x: c.border.width; y: c.border.width; width: 3; height: parent.height - 2 * y; color: Theme.urgent }

    MouseArea {
        anchors.fill: parent
        onClicked: { Notifs.activate(c.notif); c.activated(); }
    }

    ColumnLayout {
        id: lay
        x: 14; y: 10
        width: c.width - 26
        spacing: 3
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            IconImage {
                visible: c.icon !== ""
                source: c.icon
                implicitSize: 16
                asynchronous: true
            }
            Text {
                text: c.notif?.appName || "Notification"
                elide: Text.ElideRight
                Layout.fillWidth: true
                font.family: Theme.font; font.pixelSize: Theme.small; font.weight: 600
                color: Theme.muted
            }
            Text {
                text: Notifs.ago(c.notif) + (Notifs.tick, "")
                font.family: Theme.font; font.pixelSize: Theme.small
                color: Theme.muted
            }
            Text {
                text: "\u00d7"   // x (Phosphor Fill's x is a filled box)
                font.family: Theme.font; font.pixelSize: 20; font.weight: 300
                Layout.topMargin: -3
                color: xm.containsMouse ? Theme.fg : Theme.muted
                MouseArea {
                    id: xm
                    anchors.fill: parent; anchors.margins: -6
                    hoverEnabled: true
                    onClicked: c.closeClicked()
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    text: c.notif?.summary ?? ""
                    visible: text !== ""
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    font.family: Theme.font; font.pixelSize: Theme.size; font.weight: 600
                    color: Theme.fg
                }
                Text {
                    text: c.notif?.body ?? ""
                    visible: text !== ""
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    maximumLineCount: 4
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    font.family: Theme.font; font.pixelSize: 13
                    color: Theme.fg
                    opacity: 0.85
                }
            }
            Image {
                id: pic
                visible: (c.notif?.image ?? "") !== "" && status === Image.Ready
                source: c.notif?.image ?? ""
                Layout.preferredWidth: 48; Layout.preferredHeight: 48
                Layout.alignment: Qt.AlignTop
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize: Qt.size(96, 96)
            }
        }
        Flow {
            readonly property var acts: (c.notif?.actions ?? []).filter(a => a.identifier !== "default" && a.text !== "")
            visible: acts.length > 0
            Layout.fillWidth: true
            Layout.topMargin: 4
            spacing: 6
            Repeater {
                model: parent.acts
                Btn {
                    required property var modelData
                    text: modelData.text
                    onClicked: { modelData.invoke(); c.activated(); }
                }
            }
        }
    }
}
