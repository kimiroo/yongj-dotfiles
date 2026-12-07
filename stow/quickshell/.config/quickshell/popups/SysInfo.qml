// CPU / GPU / memory details (bar items). arg = cpu | gpu | mem. Numbers: scripts/sysinfo, every 2 s.
// One layout for all three, fixed width: title, named usage bars, three small number boxes,
// (CPU: one small bar per thread; GPU: fan/clock line), then the top 5 apps (same-name processes added up).
// Tabs at the top: Overview / Processes (the whole list, scrolls). GPU: apps sorted by 3D (3D/compute %, like
// the 3D bar); click the app list to sort by VRAM and back; the heading shows the current order.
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
    spacing: 0
    property int panelWidth: 380
    implicitWidth: panelWidth         // fixed: long names elide instead of widening the popup
    readonly property int inner: panelWidth - Theme.padL - Theme.padR

    // the last numbers (SysCache) are shown at once as a placeholder with the final layout;
    // the fresh ones replace them in place
    property var fresh: null
    readonly property var info: fresh || SysCache.data[arg] || ({ title: "", bars: [], stats: [], procs: [] })
    readonly property bool loaded: !!fresh || !!SysCache.data[arg]   // the host shows the popup when true

    property string tab: "overview"   // overview | processes
    property bool byUtil: true        // GPU: sort apps by 3D (default) or by VRAM

    // the app list's value column: CPU %, MiB, or GPU VRAM / utilization
    readonly property string key: arg === "cpu" ? "cpu" : arg === "mem" ? "mem" : byUtil ? "util" : "vram"
    readonly property var procs: {
        const l = (info.procs || []).slice();
        if (arg === "gpu") l.sort((a, b) => (b[key] ?? -1) - (a[key] ?? -1));
        return l;
    }
    function value(x) {
        const v = x[key];
        if (v === null || v === undefined) return "-";
        return key === "cpu" ? v.toFixed(1) + "%" : key === "util" ? v + "%" : v + " MiB";
    }
    readonly property string order: arg === "cpu" ? "CPU" : arg === "mem" ? "Memory" : byUtil ? "3D" : "VRAM"

    Process {
        id: q
        command: [Quickshell.env("HOME") + "/.config/quickshell/scripts/sysinfo", p.arg || "cpu"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { const o = JSON.parse(text); if (o.title !== undefined) { p.fresh = o; SysCache.store(p.arg, o); } }
                catch (e) { p.fresh = p.fresh || ({ title: "No data", bars: [], stats: [], procs: [] }); }
            }
        }
    }
    // the host sets arg right after creating the popup: start once that is in (callLater = after
    // the command binding has caught up; several calls in a row run once)
    function start() { if (p.arg !== "" && !q.running) q.running = true; }
    onArgChanged: Qt.callLater(start)
    Component.onCompleted: Qt.callLater(start)
    Timer { interval: 2000; repeat: true; running: true; onTriggered: p.start() }

    // ---- title + tabs ----
    Heading {
        title: true
        text: p.info.title || " "
        Btn { text: "Overview"; checkable: true; checked: p.tab === "overview"; onClicked: p.tab = "overview" }
        Btn { text: "Processes"; checkable: true; checked: p.tab === "processes"; onClicked: p.tab = "processes" }
    }

    // ---- overview ----
    ColumnLayout {
        visible: p.tab === "overview"
        Layout.leftMargin: Theme.padL; Layout.rightMargin: Theme.padR
        Layout.preferredWidth: p.inner
        spacing: 0
        // named usage bars: label, bar, value (CPU: Overall; GPU: 3D, VRAM, Memory bus, Encode, Decode, PCIe;
        // memory: RAM, Swap)
        Repeater {
            model: p.info.bars || []
            RowLayout {
                required property var modelData
                required property int index
                Layout.topMargin: index === 0 ? 2 : 0
                Layout.preferredHeight: 22
                spacing: 10
                Text {
                    Layout.preferredWidth: 78
                    text: modelData.label
                    font.family: Theme.font; font.pixelSize: Theme.size; color: Theme.fg
                }
                Level {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    frac: modelData.frac || 0
                    hot: (modelData.frac || 0) > 0.9
                }
                Text {
                    Layout.preferredWidth: 96
                    horizontalAlignment: Text.AlignRight
                    text: modelData.value
                    font.family: Theme.mono; font.pixelSize: Theme.size; color: Theme.fg
                }
            }
        }
        // three number boxes
        RowLayout {
            Layout.topMargin: 10
            spacing: 8
            Repeater {
                model: p.info.stats || []
                Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1          // equal thirds
                    implicitHeight: col.implicitHeight + 14
                    color: Theme.surface
                    border.width: 1; border.color: Theme.border
                    ColumnLayout {
                        id: col
                        anchors.left: parent.left; anchors.right: parent.right
                        anchors.leftMargin: 10; anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: modelData.value
                            font.family: Theme.mono; font.pixelSize: Theme.size; font.weight: 600; color: Theme.fg
                        }
                        Text {
                            text: modelData.label
                            font.family: Theme.font; font.pixelSize: Theme.small; color: Theme.muted
                        }
                    }
                }
            }
        }
        // CPU: one small bar per thread
        Item {
            visible: !!p.info.threads
            Layout.fillWidth: true
            Layout.topMargin: 12
            implicitHeight: 46
            Row {
                id: th
                anchors.fill: parent
                readonly property int n: (p.info.threads || []).length
                // label every `step`-th thread: a 2-digit number needs ~18 px
                readonly property int step: Math.max(1, Math.ceil(18 / Math.max(1, (width - spacing * (n - 1)) / Math.max(1, n) + spacing)))
                spacing: 3
                Repeater {
                    model: p.info.threads || []
                    Item {
                        required property real modelData
                        required property int index
                        width: (th.width - th.spacing * (th.n - 1)) / Math.max(1, th.n)
                        height: th.height
                        // bar on top, the thread's number (00, 01 ... = Linux cpu0, cpu1 ...) under it. With many
                        // threads the bars get narrow: then only every n-th number, so they never overlap
                        Item {
                            id: barBox
                            width: parent.width; height: parent.height - 16
                            Rectangle { anchors.fill: parent; color: Theme.surface2 }
                            Rectangle {
                                anchors.bottom: parent.bottom
                                width: parent.width
                                height: Math.max(1, Math.round(parent.height * Math.min(1, modelData)))
                                color: modelData > 0.9 ? Theme.urgent : Theme.accent
                            }
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            visible: index % th.step === 0
                            text: String(index).padStart(String(th.n - 1).length, "0")   // 00 .. 11
                            font.family: Theme.mono; font.pixelSize: 11; color: Theme.muted
                        }
                    }
                }
            }
        }
        Text {
            visible: !!p.info.threads
            Layout.topMargin: 4
            text: "Threads"
            font.family: Theme.font; font.pixelSize: Theme.small; color: Theme.muted
        }
        // GPU: fan / clocks
        Text {
            visible: !!p.info.note
            Layout.topMargin: 8
            text: p.info.note || ""
            font.family: Theme.font; font.pixelSize: Theme.small; color: Theme.muted
        }
    }

    // ---- app list: top 5 on Overview, all on Processes ----
    Heading {
        text: p.tab === "overview" ? "Top apps" : "Apps (" + p.procs.length + ")"
        Text {
            // the current order; GPU: click the list (or this) to switch
            text: "[" + p.order + "]"
            font.family: Theme.font; font.pixelSize: Theme.small
            color: p.arg === "gpu" && (sortMa.containsMouse || listMa.containsMouse) ? Theme.accent : Theme.muted
            MouseArea { id: sortMa; anchors.fill: parent; hoverEnabled: p.arg === "gpu"; enabled: p.arg === "gpu"; onClicked: p.byUtil = !p.byUtil }
        }
    }
    Item {
        Layout.fillWidth: true
        Layout.leftMargin: Theme.padL; Layout.rightMargin: Theme.padR; Layout.bottomMargin: 10
        readonly property int rowH: 22
        readonly property int rows: p.tab === "overview" ? 5 : 14
        implicitHeight: rowH * rows
        ListView {
            id: list
            anchors.fill: parent
            clip: true
            interactive: p.tab === "processes"
            boundsBehavior: Flickable.StopAtBounds
            model: p.tab === "overview" ? p.procs.slice(0, 5) : p.procs
            delegate: RowLayout {
                required property var modelData
                width: list.width
                height: 22
                spacing: 6
                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: modelData.name
                    font.family: Theme.font; font.pixelSize: Theme.size; color: Theme.fg
                }
                Text {
                    visible: modelData.count > 1
                    text: "×" + modelData.count
                    font.family: Theme.font; font.pixelSize: Theme.small; color: Theme.muted
                }
                Text {
                    Layout.minimumWidth: 70
                    horizontalAlignment: Text.AlignRight
                    text: p.value(modelData)
                    font.family: Theme.mono; font.pixelSize: Theme.size; color: Theme.fg
                }
            }
        }
        MouseArea {
            id: listMa
            anchors.fill: parent
            enabled: p.arg === "gpu"
            hoverEnabled: p.arg === "gpu"
            acceptedButtons: Qt.LeftButton
            onClicked: p.byUtil = !p.byUtil
            onWheel: w => w.accepted = false     // let the list scroll
        }
    }
}
