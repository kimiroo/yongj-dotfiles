// Usage bar (sysinfo): 140x6, accent fill, red when hot.
import QtQuick
import qs

Item {
    property real frac: 0
    property bool hot: false
    implicitWidth: 140
    implicitHeight: 6
    Rectangle { anchors.fill: parent; color: Theme.surface2 }
    Rectangle { width: parent.width * Math.max(0, Math.min(1, frac)); height: parent.height; color: hot ? Theme.urgent : Theme.accent }
}
