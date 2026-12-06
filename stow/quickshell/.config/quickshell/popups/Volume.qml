// Volume (under the bar item): output volume + mute, output device, per-app volume. Pipewire service.
// Output list: scripts/audio - also the outputs that need a card profile switch (the other monitor on GPU
// HDMI/DP audio), by monitor name. Click = use it (playing apps move too). Right-click = hide ("disable");
// hidden ones are listed again under "Hidden (n)".
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Widgets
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
    // Quickshell: an app's playback stream is isStream AND isSink (it feeds a sink); devices are not streams.
    // (media.class is not in `properties` until a node is tracked, so it cannot be used to filter.)
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isSink && n.isStream)
    PwObjectTracker { objects: p.sinks.concat(p.streams) }

    readonly property string audio: Quickshell.env("HOME") + "/.config/quickshell/scripts/audio"
    property var outs: []
    property bool loaded: false
    property bool showHidden: false
    property string busyKey: ""
    readonly property var shown: outs.filter(o => !o.hidden)
    readonly property var hiddenOuts: outs.filter(o => o.hidden)
    function refresh() { list.running = true; }
    onSinksChanged: refresh()
    Process {
        id: list
        running: true
        command: [p.audio, "outputs"]
        stdout: StdioCollector { onStreamFinished: { try { p.outs = JSON.parse(text); } catch (e) {} p.loaded = true; } }
    }
    Component { id: runC; Run {} }
    function run(args, key) {
        busyKey = key || "";
        const r = runC.createObject(p, { command: [p.audio].concat(args), done: () => { p.busyKey = ""; p.refresh(); } });
        r.running = true;
    }

    // Steam games (incl. Proton): pid -> Steam app id, read from the process environment (scripts/audio)
    property var steamIds: ({})
    readonly property string pids: streams.map(n => n.properties["application.process.id"] || "").filter(x => x).join(" ")
    onPidsChanged: if (pids !== "") steamQ.running = true
    Process {
        id: steamQ
        command: [p.audio, "steam-ids"].concat(p.pids.split(" "))
        stdout: StdioCollector { onStreamFinished: { try { p.steamIds = JSON.parse(text); } catch (e) {} } }
    }
    // app icon, first that exists: the stream's icon name, Steam's game icon, the .desktop entry,
    // the binary / app name as an icon name (firefox). "" = none
    function appIcon(n) {
        const pr = n.properties || {};
        const ok = name => name ? Quickshell.iconPath(String(name), true) : "";
        const bin = pr["application.process.binary"] || "", app = pr["application.name"] || "";
        const sid = steamIds[pr["application.process.id"] || ""];
        let i = ok(pr["application.icon-name"]) || (sid ? ok("steam_icon_" + sid) : "");
        for (const key of [bin, app]) {
            if (i || !key) continue;
            const e = DesktopEntries.heuristicLookup(key.replace(/\.exe$/i, ""));
            if (e) i = ok(e.icon);
        }
        return i || ok(bin) || ok(app.toLowerCase());
    }

    function pct(v) { return String(Math.round(v * 100)).padStart(3, " ") + "%"; }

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
    component OutRow: MenuRow {
        required property var modelData
        text: modelData.label
        maxTextWidth: 190
        trail: p.busyKey === modelData.key ? "Switching…" : modelData.hidden ? "Hidden" : modelData.detail
        muted: !modelData.default
        current: modelData.default
        onClicked: if (!modelData.default) p.run(modelData.action, modelData.key)
        onRightClicked: p.run([modelData.hidden ? "unhide" : "hide", modelData.key])
    }
    Repeater { model: p.shown; OutRow {} }
    Note { visible: p.loaded && p.shown.length === 0; text: "No output devices" }
    MenuRow {
        visible: p.hiddenOuts.length > 0
        text: (p.showHidden ? "Hide hidden" : "Hidden") + " (" + p.hiddenOuts.length + ")"
        muted: true
        trail: p.showHidden ? "\u2303" : "\u2304"
        onClicked: p.showHidden = !p.showHidden
    }
    Repeater { model: p.showHidden ? p.hiddenOuts : []; OutRow {} }
    Text {
        Layout.leftMargin: Theme.padL; Layout.topMargin: 2
        text: "Right-click: hide / show"
        font.family: Theme.font; font.pixelSize: Theme.small; color: Theme.muted
    }

    Heading { text: "Apps" }
    Note { visible: p.streams.length === 0; text: "No apps playing audio" }
    Repeater {
        model: p.streams
        ColumnLayout {
            required property var modelData
            Layout.leftMargin: Theme.padL; Layout.rightMargin: Theme.padR; Layout.topMargin: 4; Layout.bottomMargin: 4
            spacing: 2
            RowLayout {
                spacing: 8
                IconImage {
                    readonly property string src: p.appIcon(modelData)
                    implicitSize: 18
                    source: src
                    visible: src !== ""
                }
                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: modelData.properties["application.name"] || modelData.properties["media.name"] || modelData.name
                    font.family: Theme.font; font.pixelSize: Theme.size; color: Theme.fg
                }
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
