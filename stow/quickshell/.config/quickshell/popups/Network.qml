// Network (under the bar item). Data and actions: scripts/net (nmcli).
// Wired: name + IP/subnet; right-click switches to the live transfer rate (never disconnects).
// VPN / WireGuard: click = connect / disconnect (shown only if one exists). Right-click: Connect / Disconnect,
// Auto-connect on/off ("Auto" in the row while on). Importing a config stays on the command line (README).
// Wi-Fi: On/Off, Rescan; connected + saved networks first, the rest under "Other networks".
// Click: disconnect / connect saved / join open / ask for the password inline (with "Auto-connect").
// Right-click a network: its actions inline - Connect / Disconnect, Forget (saved), Auto-connect on/off (saved).
// Disconnect keeps the network saved; NetworkManager does not reconnect the device until you connect again.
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
    signal done()
    spacing: 0
    property int panelWidth: 360

    readonly property string net: Quickshell.env("HOME") + "/.config/quickshell/scripts/net"
    property var st: ({ eth: [], vpn: [], wifi: null })
    property var busy: ({})       // key -> "Connecting…" etc.
    property var errors: ({})     // key -> message
    property string ask: ""       // ssid whose password field is open
    property string opts: ""      // ssid whose right-click actions are open
    property bool joinAuto: true  // "Auto-connect" for a network you join now
    property var rateMode: ({})   // dev -> true = show live rate
    property var rates: ({})      // dev -> [rx/s, tx/s]
    property var prevBytes: ({})
    property bool loaded: false   // the host shows the popup once the first status is in

    Component { id: runC; Run {} }
    function run(args, done, input) {
        const r = runC.createObject(p, { command: [p.net].concat(args), done: done || null, input: input || "" });
        r.running = true;
    }
    function refresh() { status.running = true; }
    function vpnToggle(v, key) {
        if (v.active) act(key, "Disconnecting…", ["down", v.name]);
        else act(key, "Connecting…", ["up", v.name], "Connection failed (needs a password? try nmcli)");
    }
    function setBusy(k, text) { const b = Object.assign({}, busy); if (text) b[k] = text; else delete b[k]; busy = b; }
    function setError(k, text) { const e = Object.assign({}, errors); if (text) e[k] = text; else delete e[k]; errors = e; }
    function act(key, text, args, failText, input) {
        setError(key, "");
        setBusy(key, text);
        run(args, ok => { setBusy(key, ""); if (!ok && failText) setError(key, failText); refresh(); }, input);
    }

    Process {
        id: status
        command: [p.net, "status"]
        running: true
        stdout: StdioCollector { onStreamFinished: { try { p.st = JSON.parse(text); } catch (e) {} p.loaded = true; } }
    }
    Component.onCompleted: run(["rescan"], () => refresh())

    // live rate for wired devices: sample every second while any row shows it
    Timer {
        interval: 1000; repeat: true
        running: Object.values(p.rateMode).some(x => x)
        onTriggered: bytes.running = true
    }
    Process {
        id: bytes
        command: [p.net, "bytes"]
        stdout: StdioCollector {
            onStreamFinished: {
                let b = {}; try { b = JSON.parse(text); } catch (e) { return; }
                const r = {};
                for (const d in b) {
                    const prev = p.prevBytes[d] || b[d];
                    r[d] = [b[d][0] - prev[0], b[d][1] - prev[1]];
                }
                p.prevBytes = b; p.rates = r;
            }
        }
    }
    function human(bps) {
        for (const u of ["B/s", "KB/s", "MB/s", "GB/s"]) {
            if (bps < 1000 || u === "GB/s") return (u === "B/s" ? bps.toFixed(0) : bps.toFixed(1)).padStart(5, " ") + " " + u;
            bps /= 1000;
        }
    }
    function ethText(e) {
        if (e.state !== "connected") return e.state === "unavailable" ? "No cable" : "Disconnected";
        if (rateMode[e.dev]) { const r = rates[e.dev] || [0, 0]; return "↓ " + human(r[0]) + "  ↑ " + human(r[1]); }
        return e.ip;
    }

    function wifiClick(n) {
        const dev = st.wifi.dev;
        setError(n.ssid, "");
        if (n.inUse) act(n.ssid, "Disconnecting…", ["disconnect", dev]);
        else if (n.saved) act(n.ssid, "Connecting…", ["up", n.ssid], "Connection failed");
        else if (n.sec.includes("802.1X")) setError(n.ssid, "802.1X is not supported here (use nmcli)");
        else if (n.sec === "") act(n.ssid, "Connecting…", ["wifi-open", dev, n.ssid, joinAuto ? "yes" : "no"], "Connection failed");
        else { opts = ""; ask = ask === n.ssid ? "" : n.ssid; }
    }

    Heading { title: true; text: "Network" }

    // ---- wired ----
    Heading { visible: p.st.eth.length > 0; text: "Wired" }
    Repeater {
        model: p.st.eth
        MenuRow {
            required property var modelData
            readonly property bool up: modelData.state === "connected"
            text: modelData.conn || modelData.dev
            maxTextWidth: 170
            trail: p.ethText(modelData)
            trailMono: true
            muted: !up
            current: up
            // right-click only: left click does nothing, so nothing happens by accident
            onRightClicked: { const m = Object.assign({}, p.rateMode); m[modelData.dev] = !m[modelData.dev]; p.rateMode = m; if (m[modelData.dev]) bytes.running = true; }
        }
    }

    // ---- VPN / WireGuard ----
    Heading { visible: p.st.vpn.length > 0; text: "VPN" }
    Repeater {
        model: p.st.vpn
        ColumnLayout {
            required property var modelData
            readonly property string key: "vpn:" + modelData.name
            spacing: 0
            Layout.fillWidth: true
            MenuRow {
                text: modelData.name
                maxTextWidth: 200
                trail: p.busy[key] || ((modelData.auto ? "Auto  " : "")
                                       + (modelData.active ? "Connected" : modelData.type === "wireguard" ? "WireGuard" : "VPN"))
                muted: !modelData.active
                current: modelData.active
                open: p.opts === key
                onClicked: { p.opts = ""; p.vpnToggle(modelData, key); }
                onRightClicked: { p.ask = ""; p.opts = p.opts === key ? "" : key; }
            }
            // right-click actions
            RowLayout {
                visible: p.opts === key
                Layout.leftMargin: Theme.padL; Layout.rightMargin: Theme.padR; Layout.topMargin: 2; Layout.bottomMargin: 6
                spacing: 8
                Item { Layout.fillWidth: true }
                Btn {
                    text: modelData.active ? "Disconnect" : "Connect"
                    onClicked: { p.opts = ""; p.vpnToggle(modelData, key); }
                }
                Btn {
                    text: "Auto-connect"
                    checkable: true
                    checked: modelData.auto
                    onClicked: p.act(key, "Saving…", ["autoconnect", modelData.name, modelData.auto ? "no" : "yes"], "Could not change it")
                }
            }
            Note { visible: !!p.errors[key]; error: true; text: p.errors[key] || "" }
        }
    }

    // ---- Wi-Fi ----
    Heading {
        visible: p.st.wifi !== null
        text: "Wi-Fi"
        Btn { text: "Rescan"; enabled: p.st.wifi?.on ?? false; onClicked: p.act("_scan", "", ["rescan"]) }
        Btn {
            text: p.st.wifi?.on ? "On" : "Off"
            checkable: true
            checked: p.st.wifi?.on ?? false
            onClicked: p.run(["radio", p.st.wifi.on ? "off" : "on"], () => p.refresh())
        }
    }
    Note { visible: (p.st.wifi?.on ?? false) && p.st.wifi.nets.length === 0; text: "No networks found" }
    Repeater {
        // connected + saved first; "Other networks" heading before the first other one (only if there are known ones)
        model: p.st.wifi?.on ? p.st.wifi.nets : []
        ColumnLayout {
            id: w
            required property var modelData
            required property int index
            readonly property var nets: p.st.wifi.nets
            readonly property bool known: modelData.inUse || modelData.saved
            readonly property bool firstOther: !known && nets.slice(0, index).every(n => n.inUse || n.saved) && index > 0
            spacing: 0
            Layout.fillWidth: true
            Heading { visible: w.firstOther; text: "Other networks" }
            MenuRow {
                text: modelData.ssid
                maxTextWidth: 190
                after: modelData.sec !== "" ? "" : ""
                trail: p.busy[modelData.ssid] || ((modelData.inUse ? "Connected  " : modelData.saved && !modelData.auto ? "Manual  " : "")
                                                  + String(modelData.signal).padStart(3, " ") + "%")
                trailMono: !p.busy[modelData.ssid]
                muted: !modelData.inUse && !modelData.saved
                current: modelData.inUse
                open: p.opts === modelData.ssid
                onClicked: { p.opts = ""; p.wifiClick(modelData); }
                onRightClicked: { p.ask = ""; p.opts = p.opts === modelData.ssid ? "" : modelData.ssid; }
            }
            // right-click actions
            RowLayout {
                visible: p.opts === modelData.ssid
                Layout.leftMargin: Theme.padL; Layout.rightMargin: Theme.padR; Layout.topMargin: 2; Layout.bottomMargin: 6
                spacing: 8
                Item { Layout.fillWidth: true }   // buttons on the right
                Btn {
                    text: modelData.inUse ? "Disconnect" : "Connect"
                    onClicked: { p.opts = ""; p.wifiClick(modelData); }
                }
                Btn {
                    visible: modelData.saved
                    text: "Forget"
                    onClicked: { p.opts = ""; p.act(modelData.ssid, "Forgetting…", ["forget", modelData.ssid], "Could not forget it"); }
                }
                Btn {
                    visible: modelData.saved
                    text: "Auto-connect"
                    checkable: true
                    checked: modelData.auto
                    onClicked: p.act(modelData.ssid, "Saving…", ["autoconnect", modelData.ssid, modelData.auto ? "no" : "yes"], "Could not change it")
                }
            }
            RowLayout {
                visible: p.ask === modelData.ssid
                Layout.leftMargin: Theme.padL; Layout.rightMargin: Theme.padR; Layout.topMargin: 2; Layout.bottomMargin: 6
                spacing: 8
                Field {
                    id: pw
                    password: true
                    placeholder: "Password"
                    onVisibleChanged: if (visible) input.forceActiveFocus()
                    onAccepted: t => go.clicked()
                }
                Btn {
                    text: "Auto"
                    checkable: true
                    checked: p.joinAuto
                    onClicked: p.joinAuto = !p.joinAuto
                }
                Btn {
                    id: go
                    text: "Connect"
                    onClicked: if (pw.text !== "") { p.ask = ""; p.act(modelData.ssid, "Connecting…", ["wifi-psk", p.st.wifi.dev, modelData.ssid, modelData.sec, p.joinAuto ? "yes" : "no"], "Connection failed (check the password)", pw.text); pw.text = ""; }
                }
            }
            Note { visible: !!p.errors[modelData.ssid]; error: true; text: p.errors[modelData.ssid] || "" }
        }
    }
    Item { implicitHeight: 4 }
}
