// Media (under the bar item): cover art, title / artist / album · player, seek bar, prev / play / next. MPRIS.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import qs
import qs.components

RowLayout {
    id: p
    property string arg: ""
    property string corner: "cursor"
    signal done()
    spacing: 16

    // playerctld is a proxy for the other players, not a player itself
    readonly property var players: Mpris.players.values.filter(x => !x.dbusName.includes("playerctld"))
    readonly property var player: players.find(x => x.isPlaying) || players[0] || null
    property real dragPos: -1

    function mmss(s) {
        s = Math.max(0, Math.floor(s));
        const h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60, x = String(s % 60).padStart(2, "0");
        return h > 0 ? h + ":" + String(m).padStart(2, "0") + ":" + x : m + ":" + x;
    }

    // MPRIS does not push position updates: re-read every second
    Timer { interval: 1000; running: p.player?.isPlaying ?? false; repeat: true; onTriggered: p.player.positionChanged() }

    Item { implicitWidth: 0; implicitHeight: 12 }  // spacer so margins work in a RowLayout
    Rectangle {
        Layout.alignment: Qt.AlignTop
        Layout.topMargin: 12; Layout.bottomMargin: 12
        implicitWidth: 112; implicitHeight: 112
        color: Theme.surface2
        Image {
            anchors.fill: parent
            source: p.player?.trackArtUrl ?? ""
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            sourceSize: Qt.size(224, 224)
        }
    }
    ColumnLayout {
        Layout.topMargin: 12; Layout.bottomMargin: 12; Layout.rightMargin: 14
        Layout.preferredWidth: 300
        spacing: 4
        Text {
            Layout.fillWidth: true; elide: Text.ElideRight
            text: p.player ? (p.player.trackTitle || "(untitled)") : "Nothing playing"
            font.family: Theme.font; font.pixelSize: Theme.size; font.weight: 600; color: Theme.fg
        }
        Text {
            Layout.fillWidth: true; elide: Text.ElideRight
            text: p.player?.trackArtist ?? ""
            font.family: Theme.font; font.pixelSize: Theme.size; color: Theme.fg
        }
        Text {
            Layout.fillWidth: true; elide: Text.ElideRight
            text: !p.player ? "" : p.player.trackAlbum ? p.player.trackAlbum + "  ·  " + p.player.identity : p.player.identity
            font.family: Theme.font; font.pixelSize: Theme.size; color: Theme.muted
        }
        Slider {
            id: seek
            Layout.topMargin: 6
            enabled: (p.player?.canSeek ?? false) && (p.player?.length ?? 0) > 0
            to: Math.max(p.player?.length ?? 1, 1)
            value: p.dragPos >= 0 ? p.dragPos : (p.player?.position ?? 0)
            onMoved: v => p.dragPos = v
            onPressedChanged: if (!pressed && p.dragPos >= 0) { p.player.position = p.dragPos; p.dragPos = -1; }
        }
        RowLayout {
            Text { text: p.mmss(seek.value); font.family: Theme.mono; font.pixelSize: Theme.size; color: Theme.muted }
            Item { Layout.fillWidth: true }
            Text { text: p.mmss(p.player?.length ?? 0); font.family: Theme.mono; font.pixelSize: Theme.size; color: Theme.muted }
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 4
            spacing: 4
            Repeater {
                model: [["", "prev", 14], [p.player?.isPlaying ? "" : "", "play", 18], ["", "next", 14]]
                Text {
                    required property var modelData
                    text: modelData[0]
                    leftPadding: 12; rightPadding: 12; topPadding: 6; bottomPadding: 6
                    font.family: Theme.icons; font.weight: 900; font.pixelSize: modelData[2]
                    color: ctl.containsMouse ? Theme.accent : Theme.fg
                    MouseArea {
                        id: ctl
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            if (!p.player) return;
                            if (modelData[1] === "prev") p.player.previous();
                            else if (modelData[1] === "next") p.player.next();
                            else p.player.togglePlaying();
                        }
                    }
                }
            }
        }
    }
}
