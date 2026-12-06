// Text field: surface background, 1px border (blue when focused). Placeholder stays visible
// while focused and empty (GTK hid it). Korean input goes through fcitx5 (Wayland text-input).
import QtQuick
import QtQuick.Layouts
import qs

Rectangle {
    id: f
    property alias text: input.text
    property string placeholder: ""
    property bool password: false
    property alias input: input
    signal accepted(string text)
    Layout.fillWidth: true
    implicitWidth: 200
    implicitHeight: 28
    color: Theme.surface
    border.width: 1
    border.color: input.activeFocus ? Theme.accent : Theme.border
    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        echoMode: f.password ? TextInput.Password : TextInput.Normal
        font.family: Theme.font; font.pixelSize: Theme.size
        color: Theme.fg
        selectionColor: Theme.accent2
        selectedTextColor: "#ffffff"
        onAccepted: f.accepted(text)
    }
    Text {
        anchors.fill: input
        verticalAlignment: Text.AlignVCenter
        visible: input.text === "" && input.preeditText === ""
        text: f.placeholder
        font.family: Theme.font; font.pixelSize: Theme.size
        color: Theme.muted
    }
}
