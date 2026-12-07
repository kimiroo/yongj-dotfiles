// Bluetooth (under the bar item): power, Discoverable (others can find and pair with this computer while the
// popup is open: closing it turns that off again), paired devices (click = connect/disconnect, battery),
// right-click a paired device = Connect/Disconnect, Forget (unpair: pair again to use it),
// new devices (Scan 10 s, click = pair; trust + connect when done: BtAgent.qml).
// Pairing questions from the agent (BtAgent.req: PIN / code to compare / pair yes-no) open under the device
// row for a pairing started here, or under Discoverable for one another device started - like the Wi-Fi
// password row. BlueZ service + scripts/bt-agent.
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
    readonly property bool disc: adapter?.discoverable ?? false
    readonly property var devices: adapter ? adapter.devices.values : []
    readonly property var paired: devices.filter(d => d.paired || d.bonded)
    // skip nameless devices (name is just the address)
    readonly property var found: devices.filter(d => !(d.paired || d.bonded) && d.name && d.name.replace(/-/g, ":") !== d.address)
    readonly property var req: BtAgent.req
    property string opts: ""     // address of the paired device whose right-click actions are open

    function status(d) {
        if (d.pairing) return "Pairing…";
        if (d.state === BluetoothDeviceState.Connecting) return "Connecting…";
        if (d.state === BluetoothDeviceState.Disconnecting) return "Disconnecting…";
        if (!d.connected) return "";
        return "Connected" + (d.batteryAvailable ? "  " + Math.round(d.battery * 100) + "%" : "");
    }
    function setDiscoverable(v) {
        if (!adapter) return;
        adapter.pairable = true;      // always: off = pairings keep no keys (bt-agent)
        adapter.discoverable = v;
    }

    Component.onCompleted: BtAgent.popupOpen = true
    Component.onDestruction: {
        BtAgent.popupOpen = false;                       // rejects a question still open
        if (disc) setDiscoverable(false);   // closing the popup = hidden again
        if (scanStop.running && adapter) adapter.discovering = false;
    }

    // one agent question: what it wants + [PIN field] Reject / Pair (display: just the code to type)
    component Ask: ColumnLayout {
        id: ask
        property var r: null
        readonly property bool typed: r !== null && (r.kind === "pin" || r.kind === "passkey")
        spacing: 0
        Layout.fillWidth: true
        Note {
            Layout.maximumWidth: p.panelWidth - Theme.padL - Theme.padR    // wrap, never widen the panel
            text: !ask.r ? ""
                : ask.r.kind === "display" ? "Type " + ask.r.key + " on " + ask.r.name + ", then Enter"
                : ask.r.kind === "confirm" ? (ask.r.outgoing ? "" : ask.r.name + " wants to pair.\n") + "Code " + ask.r.key + " - does the device show the same?"
                : ask.r.kind === "pin" ? (ask.r.outgoing ? "" : ask.r.name + " wants to pair.\n") + "Enter its PIN (often 0000 or 1234)"
                : ask.r.kind === "passkey" ? (ask.r.outgoing ? "" : ask.r.name + " wants to pair.\n") + "Enter the code shown on it"
                : ask.r.name + " wants to pair"
        }
        ActionRow {
            visible: ask.r !== null && ask.r.kind !== "display"
            Item { Layout.fillWidth: !ask.typed }
            Field {
                id: code
                visible: ask.typed
                Layout.fillHeight: true
                placeholder: ask.r?.kind === "pin" ? "PIN" : "6-digit code"
                onVisibleChanged: { text = ""; if (visible) input.forceActiveFocus(); }
                Component.onCompleted: if (visible) input.forceActiveFocus()
                onAccepted: t => pairBtn.clicked()
            }
            Btn { Layout.fillHeight: true; text: "Reject"; onClicked: BtAgent.answer(false) }
            Btn {
                id: pairBtn
                Layout.fillHeight: true
                text: "Pair"
                onClicked: {
                    if (ask.typed && code.text.trim() === "") return;
                    BtAgent.answer(true, code.text.trim());
                }
            }
        }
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
        MenuRow {
            text: "Discoverable"
            glyph: p.disc ? "" : ""
            glyphSlot: true
            trail: p.disc ? "as " + (p.adapter?.name ?? "") : "until this closes"
            onClicked: p.setDiscoverable(!p.disc)
        }
        // another device asks to pair (only possible while Discoverable is on)
        Ask { visible: r !== null; r: p.req && !p.req.outgoing ? p.req : null }

        Heading { text: "Paired devices" }
        Note { visible: p.paired.length === 0; text: "None" }
        Repeater {
            model: p.paired
            ColumnLayout {
                id: pd
                required property var modelData
                spacing: 0
                Layout.fillWidth: true
                MenuRow {
                    text: pd.modelData.name || pd.modelData.deviceName
                    maxTextWidth: 190
                    trail: p.status(pd.modelData)
                    current: pd.modelData.connected
                    // click = connect / disconnect only (stays paired)
                    onClicked: { p.opts = ""; pd.modelData.connected ? pd.modelData.disconnect() : pd.modelData.connect(); }
                    onRightClicked: p.opts = p.opts === pd.modelData.address ? "" : pd.modelData.address
                }
                // right-click actions
                ActionRow {
                    visible: p.opts === pd.modelData.address
                    Item { Layout.fillWidth: true }
                    Btn {
                        Layout.fillHeight: true
                        text: pd.modelData.connected ? "Disconnect" : "Connect"
                        onClicked: { p.opts = ""; pd.modelData.connected ? pd.modelData.disconnect() : pd.modelData.connect(); }
                    }
                    Btn {
                        Layout.fillHeight: true
                        text: "Forget"
                        onClicked: { p.opts = ""; pd.modelData.forget(); }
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
            ColumnLayout {
                id: fd
                required property var modelData
                spacing: 0
                Layout.fillWidth: true
                MenuRow {
                    text: fd.modelData.name
                    maxTextWidth: 190
                    trail: fd.modelData.pairing ? "Pairing…" : "Pair"
                    onClicked: if (!fd.modelData.pairing) BtAgent.startPair(fd.modelData)
                }
                // the agent asks about the pairing started here: right under it
                Ask {
                    visible: r !== null
                    r: p.req && p.req.outgoing && p.req.address === fd.modelData.address ? p.req : null
                }
            }
        }
    }
    Timer { id: scanStop; interval: 10000; onTriggered: if (p.adapter) p.adapter.discovering = false }
    Item { implicitHeight: 4 }
}
