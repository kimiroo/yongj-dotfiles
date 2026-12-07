// One list line, the same in every panel: [icon] text [lock] ........ [trail] [action]
// hover or key highlight = lighter background + blue stripe on the left; current = stripe only.
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs

Item {
    id: row
    property string text: ""
    property string glyph: ""          // Font Awesome lead icon
    property string glyphFont: Theme.icons   // or Theme.mono for a Nerd Font glyph
    property bool glyphSlot: glyph !== ""   // keep the icon space even when glyph is empty (checkmarks)
    property string iconSource: ""     // image lead icon (apps)
    property bool iconSlot: iconSource !== ""   // keep the 18px icon space even without an icon
    property string trail: ""          // muted text on the right
    property bool trailMono: false
    property real trailMaxWidth: 400   // longer trails are cut on the left (paths: the end matters)
    property string after: ""          // small glyph right after the text (Wi-Fi lock)
    property bool muted: false         // gray text: only for items that cannot be used (disabled tray menu entries);
                                       // everything else is white (12-07), state is shown by the blue stripe
    property bool current: false       // stripe only (default device, connected network)
    property bool open: false          // app menu: the category being shown
    property bool danger: false        // icon turns red on hover (reboot, power off)
    property bool keyHighlight: false  // keyboard selection
    property real maxTextWidth: 260
    // optional small button at the right end (clipboard pin): shown while the row is hot, or always when
    // actionOn (then in the accent color)
    property string actionGlyph: ""
    property bool actionOn: false
    readonly property bool hovered: mouse.containsMouse || act.containsMouse
    readonly property bool hot: hovered || keyHighlight || open
    signal clicked()
    signal rightClicked()
    signal actionClicked()

    implicitHeight: Theme.rowH
    implicitWidth: lay.implicitWidth + Theme.padL + Theme.padR
    Layout.fillWidth: true

    Rectangle { anchors.fill: parent; color: row.hot ? Theme.surface2 : "transparent" }
    Rectangle { width: 2; height: parent.height; color: Theme.accent; visible: row.hot || row.current }

    RowLayout {
        id: lay
        anchors.fill: parent
        anchors.leftMargin: Theme.padL
        anchors.rightMargin: Theme.padR
        spacing: 10
        Text {
            visible: row.glyphSlot
            text: row.glyph
            Layout.preferredWidth: 18
            horizontalAlignment: Text.AlignHCenter
            font.family: row.glyphFont; font.weight: row.glyphFont === Theme.icons ? 900 : 400; font.pixelSize: Theme.size
            color: row.danger && mouse.containsMouse ? Theme.urgent : row.hot ? Theme.fg : Theme.muted
        }
        IconImage {
            visible: row.iconSlot
            source: row.iconSource
            implicitSize: 18
            asynchronous: true      // never stall the menu on a slow icon (most are already cached: shell.qml)
        }
        Text {
            text: row.text
            textFormat: Text.PlainText   // names, clipboard text: never markup
            elide: Text.ElideRight
            Layout.maximumWidth: row.maxTextWidth
            font.family: Theme.font; font.pixelSize: Theme.size
            color: row.muted ? Theme.muted : Theme.fg
        }
        Text {
            visible: row.after !== ""
            text: row.after
            Layout.leftMargin: -4
            font.family: Theme.icons; font.weight: 900; font.pixelSize: 11
            color: Theme.muted
        }
        Item { Layout.fillWidth: true; Layout.minimumWidth: row.trail !== "" ? 24 : 0 }
        Text {
            visible: row.trail !== ""
            text: row.trail
            elide: Text.ElideLeft
            Layout.maximumWidth: row.trailMaxWidth
            font.family: row.trailMono ? Theme.mono : Theme.font; font.pixelSize: Theme.size
            color: Theme.muted
        }
        Item {   // action button space: kept for every row of a list that has one, so trails line up
            visible: row.actionGlyph !== ""
            implicitWidth: 20; implicitHeight: 20
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => e.button === Qt.RightButton ? row.rightClicked() : row.clicked()
    }
    Text {
        visible: row.actionGlyph !== "" && (row.hot || row.actionOn)
        text: row.actionGlyph
        anchors.right: parent.right; anchors.rightMargin: Theme.padR
        anchors.verticalCenter: parent.verticalCenter
        width: 20; horizontalAlignment: Text.AlignHCenter
        font.family: Theme.icons; font.weight: 900; font.pixelSize: 12
        color: act.containsMouse ? Theme.fg : row.actionOn ? Theme.accent : Theme.muted
        MouseArea {   // above the row's own area: a click here is only the action
            id: act
            anchors.fill: parent; anchors.margins: -7
            hoverEnabled: true
            onClicked: row.actionClicked()
        }
    }
}
