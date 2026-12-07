// Pairing requests from the BlueZ agent (scripts/bt-agent -> `qs ipc call bt request|cancel`), shown in
// popups/Bluetooth.qml: one at a time (`req`). What reaches the screen:
//   - pairing started in the popup (Pair on a found device: `outgoing`) -> under that device's row
//   - anything else only while Discoverable is on (popup open) -> under the Discoverable row
//   - the rest is rejected at once (nobody can pair with this computer unless you opened it up)
// Kinds: pin (type a PIN), passkey (type a 6-digit number), confirm (same number on both? key = number),
// authorize (yes / no), display (type `key` on the device; nothing to answer).
// The popup closing rejects what is still open (popupOpen). A request that arrives while it is closed opens it.
pragma Singleton
import QtQuick
import QtQml
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth

Singleton {
    id: s
    property var req: null          // {id, kind, address, name, key, outgoing}
    property var outgoing: ({})     // address -> true: we asked to pair with it (popup Pair)
    property bool popupOpen: false
    signal wantPopup()              // shell.qml opens the Bluetooth popup

    readonly property string script: Quickshell.env("HOME") + "/.config/quickshell/scripts/bt-agent"

    function answer(ok, value) {
        if (!req) return;
        if (req.kind !== "display")
            Quickshell.execDetached([script, "reply", String(req.id), ok ? "yes" : "no", value ?? ""]);
        req = null;
    }
    function startPair(dev) {
        const o = Object.assign({}, outgoing); o[dev.address] = true; outgoing = o;
        dev.pair();
    }
    function donePair(address) {
        const o = Object.assign({}, outgoing); delete o[address]; outgoing = o;
        if (req && req.address === address) req = null;
    }
    onPopupOpenChanged: if (!popupOpen) answer(false)

    // newly paired (every pairing went through this agent and was asked for): trust it, so it may reconnect by
    // itself; the ones we asked to pair with also connect now (works with the popup closed too)
    Instantiator {
        model: Bluetooth.devices
        delegate: Connections {
            required property var modelData
            target: modelData
            function onPairedChanged() {
                if (!modelData.paired) return;
                modelData.trusted = true;
                if (s.outgoing[modelData.address]) modelData.connect();
                s.donePair(modelData.address);
            }
        }
    }
    // a pairing that never finished: forget it after 2 minutes (no stale pass for that device)
    Timer { id: forget; interval: 120000; onTriggered: s.outgoing = ({}) }
    onOutgoingChanged: if (Object.keys(outgoing).length) forget.restart()

    IpcHandler {
        target: "bt"
        function request(id: int, kind: string, address: string, name: string, key: string): void {
            const mine = !!s.outgoing[address];
            const disc = Bluetooth.defaultAdapter?.discoverable ?? false;
            if (!mine && !disc) {
                if (kind !== "display")
                    Quickshell.execDetached([s.script, "reply", String(id), "no"]);
                return;
            }
            if (s.req && s.req.id !== id && s.req.kind !== "display") s.answer(false);   // newest wins
            s.req = { id: id, kind: kind, address: address, name: name, key: key, outgoing: mine };
            if (!s.popupOpen) s.wantPopup();
        }
        function cancel(id: int): void {
            if (s.req && (id === 0 || s.req.id === id)) s.req = null;
        }
    }
}
