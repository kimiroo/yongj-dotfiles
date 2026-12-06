// Bluetooth (under the bar item): power, paired devices (click = connect/disconnect, battery),
// new devices (Scan 10 s, click = pair + trust + connect). BlueZ service.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs
import qs.components

ColumnLayout {
    id: p
    property string arg: ""
    property string corner: "cursor"
    signal done()
    spacing: 0
    property int panelWidth: 340

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter?.enabled ?? false
    readonly property var devices: adapter ? adapter.devices.values : []
    readonly property var paired: devices.filter(d => d.paired || d.bonded)
    // skip nameless devices (name is just the address)
    readonly property var found: devices.filter(d => !(d.paired || d.bonded) && d.name && d.name.replace(/-/g, ":") !== d.address)
    property var wantConnect: ({})   // address -> true after we asked to pair

    function status(d) {
        if (d.pairing) return "Pairing…";
        if (d.state === BluetoothDeviceState.Connecting) return "Connecting…";
        if (d.state === BluetoothDeviceState.Disconnecting) return "Disconnecting…";
        if (!d.connected) return "";
        return "Connected" + (d.batteryAvailable ? "  " + Math.round(d.battery * 100) + "%" : "");
    }

    Heading {
        title: true
        text: "Bluetooth"
        Btn {
            visible: p.adapter !== null
            text: p.on ? "On" : "Off"
            checkable: true
            checked: p.on
            onClicked: p.adapter.enabled = !p.adapter.enabled
        }
    }
    Note { visible: p.adapter === null; text: "No Bluetooth adapter" }
    Note { visible: p.adapter !== null && !p.on; text: "Bluetooth is off" }

    ColumnLayout {
        visible: p.on
        spacing: 0
        Layout.fillWidth: true
        Heading { text: "Paired devices" }
        Note { visible: p.paired.length === 0; text: "None" }
        Repeater {
            model: p.paired
            MenuRow {
                required property var modelData
                text: modelData.name || modelData.deviceName
                maxTextWidth: 190
                trail: p.status(modelData)
                muted: !modelData.connected
                current: modelData.connected
                onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()
                Connections {
                    target: modelData
                    function onPairedChanged() {
                        if (modelData.paired && p.wantConnect[modelData.address]) {
                            modelData.trusted = true;
                            modelData.connect();
                        }
                    }
                }
            }
        }
        Heading {
            text: "New devices"
            Btn {
                text: p.adapter?.discovering ? "Scanning… (10s)" : "Scan"
                enabled: !(p.adapter?.discovering ?? true)
                onClicked: { p.adapter.discovering = true; scanStop.restart(); }
            }
        }
        Repeater {
            model: p.found
            MenuRow {
                required property var modelData
                text: modelData.name
                maxTextWidth: 190
                trail: modelData.pairing ? "Pairing…" : "Pair"
                muted: true
                onClicked: { p.wantConnect[modelData.address] = true; modelData.pair(); }
            }
        }
    }
    Timer { id: scanStop; interval: 10000; onTriggered: if (p.adapter) p.adapter.discovering = false }
    Component.onDestruction: if (scanStop.running && p.adapter) p.adapter.discovering = false
    Item { implicitHeight: 4 }
}
