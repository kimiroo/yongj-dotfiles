// On-screen display for volume and brightness: a small box at the bottom center of the focused monitor
// (Mango's "active"), icon + bar + %, gone 1.5 s after the last change. Click-through, no keyboard.
//   - volume: any change of the default output's volume / mute (keys, wpctl, apps), not while the volume
//     popup is open (its slider shows it already) and not when the default output itself switches
//   - brightness: `qs ipc call osd brightness <0-100>`, sent by scripts/display step (brightness keys)
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import qs
import qs.components

Scope {
    id: o
    property bool suppressVolume: false     // shell.qml: the volume popup is open

    property string kind: ""                // "volume" | "brightness"
    property real value: 0                  // 0..1
    property bool muted: false
    property bool shown: false
    function show(k, v, m) { kind = k; value = v; muted = m; shown = true; hide.restart(); }
    Timer { id: hide; interval: 1500; onTriggered: o.shown = false }

    // ---- volume ----
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    readonly property real vol: sink?.audio?.volume ?? 0
    readonly property bool mute: sink?.audio?.muted ?? false
    // the first values after start / after the default output changes are not a "change"
    property bool armed: false
    Timer { id: arm; interval: 800; onTriggered: o.armed = true }
    onSinkChanged: { armed = false; arm.restart(); }
    Component.onCompleted: arm.start()
    function volumeMoved() { if (armed && !suppressVolume && sink?.audio) show("volume", vol, mute); }
    onVolChanged: volumeMoved()
    onMuteChanged: volumeMoved()

    // ---- brightness ----
    IpcHandler {
        target: "osd"
        function brightness(percent: int): void { o.show("brightness", percent / 100, false); }
    }

    PanelWindow {
        screen: Quickshell.screens.find(s => Mango.mon(s.name)?.active) ?? Quickshell.screens[0]
        visible: o.shown
        anchors { bottom: true }
        margins { bottom: 72 }
        implicitWidth: 280
        implicitHeight: 48
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}                      // click-through
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "osd"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Rectangle {
            anchors.fill: parent
            color: Theme.toastBg
            border.color: Theme.borderHi; border.width: 1
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16; anchors.rightMargin: 16
                spacing: 14
                Text {
                    Layout.preferredWidth: 20
                    horizontalAlignment: Text.AlignHCenter
                    // Font Awesome: sun / speaker off, low, mid, high (same as the bar)
                    text: o.kind === "brightness" ? ""
                        : o.muted ? "" : o.value < 0.34 ? "" : o.value < 0.67 ? "" : ""
                    font.family: Theme.icons; font.weight: 900; font.pixelSize: 16
                    color: o.kind === "volume" && o.muted ? Theme.urgent : Theme.fg
                }
                Level {
                    Layout.fillWidth: true
                    frac: o.value
                    opacity: o.kind === "volume" && o.muted ? 0.4 : 1
                }
                Text {
                    Layout.preferredWidth: 40
                    horizontalAlignment: Text.AlignRight
                    text: o.kind === "volume" && o.muted ? "mute" : Math.round(o.value * 100) + "%"
                    font.family: Theme.mono; font.pixelSize: 14; font.weight: 600
                    color: Theme.fg
                }
            }
        }
    }
}
