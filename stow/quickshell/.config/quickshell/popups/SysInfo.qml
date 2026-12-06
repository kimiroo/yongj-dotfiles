// CPU / GPU / memory details (bar items). arg = cpu | gpu | mem. Numbers: scripts/sysinfo, every 2 s.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs
import qs.components

ColumnLayout {
    id: p
    property string arg: ""           // set by the host right after creation
    property string corner: "cursor"
    signal done()
    spacing: 8
    // the last numbers (SysCache) are shown at once as a placeholder with the final layout;
    // the fresh ones replace them in place
    property var fresh: null
    readonly property var info: fresh || SysCache.data[arg] || ({ title: "", sections: [] })
    readonly property bool loaded: !!fresh || !!SysCache.data[arg]   // the host shows the popup when true

    Process {
        id: q
        command: [Quickshell.env("HOME") + "/.config/quickshell/scripts/sysinfo", p.arg || "cpu"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { const o = JSON.parse(text); p.fresh = o; SysCache.store(p.arg, o); }
                catch (e) { p.fresh = p.fresh || ({ title: "No data", sections: [] }); }
            }
        }
    }
    // the host sets arg right after creating the popup: start once that is in (callLater = after
    // the command binding has caught up; several calls in a row run once)
    function start() { if (p.arg !== "") q.running = true; }
    onArgChanged: Qt.callLater(start)
    Component.onCompleted: Qt.callLater(start)
    Timer { interval: 2000; repeat: true; running: true; onTriggered: p.start() }

    Text {
        Layout.topMargin: 12; Layout.leftMargin: 14; Layout.rightMargin: 14
        text: p.info.title || " "
        font.family: Theme.font; font.pixelSize: Theme.size; font.weight: 600; color: Theme.fg
    }
    Repeater {
        model: p.info.sections
        ColumnLayout {
            required property var modelData
            required property int index
            Layout.leftMargin: 14; Layout.rightMargin: 14
            Layout.bottomMargin: index === p.info.sections.length - 1 ? 12 : 0
            spacing: 4
            Text {
                visible: !!modelData.heading
                Layout.topMargin: 4
                text: modelData.heading || ""
                font.family: Theme.font; font.pixelSize: Theme.small; font.weight: 600; color: Theme.muted
            }
            GridLayout {
                columns: 4
                columnSpacing: 14
                rowSpacing: 4
                Repeater {
                    model: modelData.rows.length * 4
                    Item {
                        required property int index
                        readonly property var r: modelData.rows[Math.floor(index / 4)]
                        readonly property int c: index % 4
                        implicitWidth: c === 1 ? (r[1] === null ? 0 : 140) : t.implicitWidth
                        implicitHeight: t.implicitHeight
                        Layout.alignment: c === 0 ? Qt.AlignLeft : Qt.AlignRight
                        Text {
                            id: t
                            visible: c !== 1
                            anchors.right: c === 0 ? undefined : parent.right
                            text: c === 0 ? r[0] : (r[c] ?? "")
                            font.family: c === 0 ? Theme.font : Theme.mono
                            font.pixelSize: Theme.size
                            color: Theme.fg
                        }
                        Level {
                            visible: c === 1 && r[1] !== null
                            anchors.verticalCenter: parent.verticalCenter
                            frac: r[1] ?? 0
                            hot: p.arg === "cpu" && r[0] !== "all" && (r[1] ?? 0) > 0.9
                        }
                    }
                }
            }
        }
    }
}
