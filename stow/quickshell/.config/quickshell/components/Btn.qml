// Small flat button (12px). checkable: filled blue when checked (On/Off, Mute).
import QtQuick
import qs

Rectangle {
    id: b
    property string text: ""
    property bool checkable: false
    property bool checked: false
    signal clicked()
    implicitWidth: label.implicitWidth + 20
    implicitHeight: label.implicitHeight + 4
    color: checked ? Theme.accent2 : Theme.surface
    border.width: 1
    border.color: checked ? Theme.accent2 : mouse.containsMouse ? Theme.accent : Theme.border
    opacity: enabled ? 1 : 0.5
    Text {
        id: label
        anchors.centerIn: parent
        text: b.text
        font.family: Theme.font; font.pixelSize: Theme.small
        color: b.checked ? "#ffffff" : Theme.fg
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: b.clicked()
    }
}
