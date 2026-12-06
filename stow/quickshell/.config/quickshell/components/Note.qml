// Inset one-line text: "Bluetooth is off", errors (error: true).
import QtQuick
import QtQuick.Layouts
import qs

Text {
    property bool error: false
    Layout.fillWidth: true
    Layout.leftMargin: Theme.padL
    Layout.rightMargin: Theme.padR
    Layout.topMargin: 4
    Layout.bottomMargin: 6
    wrapMode: Text.Wrap
    font.family: Theme.font
    font.pixelSize: error ? Theme.small : Theme.size
    color: error ? Theme.urgent : Theme.muted
}
