// Volume (under the bar item): output volume + mute, output device, per-app volume. Pipewire service.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.components

ColumnLayout {
    id: p
    property string arg: ""
    property string corner: "cursor"
    signal done()
    spacing: 0
    property int panelWidth: 340

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    // playback streams (apps) output audio: isStream and not isSink
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isStream && !n.isSink)
    PwObjectTracker { objects: p.sinks.concat(p.streams) }

    function pct(v) { return String(Math.round(v * 100)).padStart(3, " ") + "%"; }
    // default device + move every playing stream to it (like before)
    function setDefault(name) {
        Quickshell.execDetached(["sh", "-c", 'pactl set-default-sink "$1"; for i in $(pactl list short sink-inputs | cut -f1); do pactl move-sink-input "$i" "$1"; done', "sh", name]);
    }

    Heading {
        title: true
        text: "Volume"
        Btn {
            visible: p.sink !== null
            text: "Mute"
            checkable: true
            checked: p.sink?.audio?.muted ?? false
            onClicked: p.sink.audio.muted = !p.sink.audio.muted
        }
    }
    RowLayout {
        visible: p.sink !== null
        Layout.leftMargin: Theme.padL; Layout.rightMargin: Theme.padR; Layout.topMargin: 4; Layout.bottomMargin: 4
        spacing: 10
        Slider { value: (p.sink?.audio?.volume ?? 0) * 100; onMoved: v => p.sink.audio.volume = v / 100 }
        Text { text: p.pct(p.sink?.audio?.volume ?? 0); font.family: Theme.mono; font.pixelSize: Theme.size; color: Theme.fg }
    }

    Heading { text: "Output device" }
    Repeater {
        model: p.sinks
        MenuRow {
            required property var modelData
            readonly property bool isDefault: modelData === p.sink
            text: modelData.description || modelData.name
            maxTextWidth: 300
            muted: !isDefault
            current: isDefault
            onClicked: p.setDefault(modelData.name)
        }
    }

    Heading { text: "Apps" }
    Note { visible: p.streams.length === 0; text: "No apps playing audio" }
    Repeater {
        model: p.streams
        ColumnLayout {
            required property var modelData
            Layout.leftMargin: Theme.padL; Layout.rightMargin: Theme.padR; Layout.topMargin: 4; Layout.bottomMargin: 4
            spacing: 2
            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: modelData.properties["application.name"] || modelData.properties["media.name"] || modelData.name
                font.family: Theme.font; font.pixelSize: Theme.size; color: Theme.fg
            }
            RowLayout {
                spacing: 10
                Slider { value: (modelData.audio?.volume ?? 0) * 100; onMoved: v => modelData.audio.volume = v / 100 }
                Text { text: p.pct(modelData.audio?.volume ?? 0); font.family: Theme.mono; font.pixelSize: Theme.size; color: Theme.fg }
            }
        }
    }
    Item { implicitHeight: 4 }
}
