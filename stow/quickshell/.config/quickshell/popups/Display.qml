// Displays (bar button with the monitor icon), like Twinkle Tray on Windows: one brightness slider per
// monitor (DDC/CI through ddcutil, a laptop's built-in screen through its backlight; `scripts/display`), a power button per monitor, and "Turn off displays"
// (all off until the mouse or keyboard is used). Monitors without DDC/CI get no slider ("No DDC/CI").
// Scrolling on the bar button changes every monitor's brightness by 5.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs
import qs.components

ColumnLayout {
    id: p
    property string arg: ""
    property string corner: "cursor"
    property bool loaded: false
    signal done()
    spacing: 0
    property int panelWidth: 300

    readonly property string script: Quickshell.env("HOME") + "/.config/quickshell/scripts/display"
    property var mons: []
    property bool hasDdcutil: true

    Process {
        id: lister
        running: true
        command: [p.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { p.mons = JSON.parse(text); } catch (e) { p.mons = []; }
                p.loaded = true;
            }
        }
    }
    Process {
        running: true
        command: ["sh", "-c", "command -v ddcutil"]
        onExited: code => p.hasDdcutil = code === 0
    }
    function refresh() { lister.running = false; lister.running = true; }

    Heading { text: "Displays"; title: true }

    Repeater {
        model: p.mons
        ColumnLayout {
            id: mon
            required property var modelData
            required property int index
            spacing: 0
            Layout.fillWidth: true
            property real level: modelData.brightness ?? 0
            // drag: show at once, send to the monitor at most every 120 ms (DDC is slow), last value always
            property real pendingValue: -1
            Timer {
                id: send; interval: 120
                onTriggered: {
                    if (mon.pendingValue < 0) return;
                    Quickshell.execDetached([p.script, "set", String(mon.modelData.bus), String(Math.round(mon.pendingValue))]);
                    mon.pendingValue = -1;
                }
            }
            function setLevel(v) { level = v; pendingValue = v; if (!send.running) send.start(); }

            Heading {
                text: mon.modelData.label + "  ·  " + mon.modelData.name
                Text {
                    visible: mon.modelData.brightness !== null
                    text: Math.round(mon.level / mon.modelData.max * 100) + "%"
                    font.family: Theme.mono; font.pixelSize: Theme.small
                    color: Theme.muted
                }
                Btn {
                    text: mon.modelData.on ? "Turn off" : "Turn on"
                    onClicked: {
                        Quickshell.execDetached([p.script, "power", mon.modelData.name, mon.modelData.on ? "off" : "on"]);
                        refreshLater.restart();
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: Theme.padL
                Layout.rightMargin: Theme.padR
                Layout.bottomMargin: 8
                visible: mon.modelData.brightness !== null
                spacing: 10
                Text {
                    text: ""   // sun
                    font.family: Theme.icons; font.weight: 900; font.pixelSize: 12
                    color: Theme.muted
                }
                Slider {
                    value: mon.level
                    to: mon.modelData.max
                    onMoved: v => mon.setLevel(v)
                }
            }
            Note {
                visible: mon.modelData.brightness === null
                text: p.hasDdcutil ? "No DDC/CI (brightness not adjustable)" : "Brightness needs ddcutil"
            }
        }
    }
    Timer { id: refreshLater; interval: 400; onTriggered: p.refresh() }

    Sep {}
    MenuRow {
        text: "Turn off displays"
        glyph: ""   // moon
        trail: "until input"
        onClicked: { Quickshell.execDetached([p.script, "off"]); p.done(); }
    }
    Item { implicitHeight: 4 }
}
