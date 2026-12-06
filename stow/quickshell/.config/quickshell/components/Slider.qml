// Flat slider: 4px track, accent fill, 12px square handle. value 0..to; moved(v) while dragging/clicking.
import QtQuick
import QtQuick.Layouts
import qs

Item {
    id: s
    property real value: 0
    property real to: 100
    readonly property bool pressed: mouse.pressed
    signal moved(real v)
    Layout.fillWidth: true
    implicitWidth: 240
    implicitHeight: 16
    opacity: enabled ? 1 : 0.4
    readonly property real frac: to > 0 ? Math.max(0, Math.min(1, value / to)) : 0
    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 4; color: Theme.surface2 }
    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width * s.frac; height: 4; color: Theme.accent }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: (parent.width - width) * s.frac
        width: 12; height: 12; color: Theme.fg
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        function set(x) { s.moved(Math.round(Math.max(0, Math.min(1, x / width)) * s.to * 10) / 10) }
        onPressed: e => set(e.x)
        onPositionChanged: e => { if (pressed) set(e.x) }
    }
}
