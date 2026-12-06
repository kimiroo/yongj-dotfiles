// Section heading (12px, muted) or panel title (title: true, 14px/600), with optional widgets on the right.
import QtQuick
import QtQuick.Layouts
import qs

Item {
    id: h
    property string text: ""
    property bool title: false
    default property alias extras: rightBox.data
    Layout.fillWidth: true
    implicitWidth: lay.implicitWidth + Theme.padL + Theme.padR
    implicitHeight: lay.implicitHeight + (title ? 16 : 14)
    RowLayout {
        id: lay
        anchors.fill: parent
        anchors.leftMargin: Theme.padL
        anchors.rightMargin: Theme.padR
        anchors.topMargin: h.title ? 10 : 10
        anchors.bottomMargin: h.title ? 6 : 4
        spacing: 8
        Text {
            text: h.text
            Layout.fillWidth: true
            font.family: Theme.font; font.weight: 600
            font.pixelSize: h.title ? Theme.size : Theme.small
            color: h.title ? Theme.fg : Theme.muted
        }
        RowLayout { id: rightBox; spacing: 6 }
    }
}
