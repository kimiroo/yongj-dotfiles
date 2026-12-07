// Caffeine (bar cup): status, Disabled / Indefinite / presets (the current one = stripe), custom duration
// ("1h30m", "45m" or "until 18:00", Enter), Keep screen on (check). Logic: ~/.config/caffeine/caffeine.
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
    property int panelWidth: 250

    readonly property string caf: Quickshell.env("HOME") + "/.config/caffeine/caffeine"
    property var st: ({ state: null, keep_display_on: true, text: "" })
    property var presets: ["15m", "30m", "1h", "2h"]
    property string error: ""
    property bool loaded: false    // the host shows the popup once the status is in

    Component { id: runC; Run {} }
    function status() { stat.running = true; }
    function act(args) {
        const r = runC.createObject(p, { command: [p.caf].concat(args) });
        r.stderr = errC.createObject(r);
        r.done = ok => { if (ok) p.done(); else { p.error = (r.stderr.text || "failed").trim().replace(/^caffeine: /, ""); } };
        r.running = true;
    }
    Component { id: errC; StdioCollector {} }
    function human(x) {
        let m = /^(\d+)m$/.exec(x); if (m) return m[1] + " minutes";
        m = /^(\d+)h$/.exec(x); if (m) return m[1] + " hour" + (m[1] > 1 ? "s" : "");
        return x;
    }

    Process {
        id: stat
        command: [p.caf, "status", "--json"]
        running: true
        stdout: StdioCollector { onStreamFinished: { try { p.st = JSON.parse(text); } catch (e) {} p.loaded = true; } }
    }
    Timer { interval: 20000; repeat: true; running: true; onTriggered: p.status() }
    FileView {
        path: Quickshell.env("HOME") + "/.config/caffeine/config.json"
        onLoaded: { try { p.presets = JSON.parse(text()).presets || p.presets; } catch (e) {} }
    }

    Heading { title: true; text: "Caffeine" }
    Text {
        Layout.leftMargin: Theme.padL; Layout.bottomMargin: 6
        text: p.st.text
        font.family: Theme.font; font.pixelSize: Theme.size; color: Theme.muted
    }
    MenuRow {
        text: "Disabled"; glyph: "\ue330"   // moon (sleep). zzz (Nerd md-sleep) was too small next to the others
        current: !p.st.state
        onClicked: p.st.state ? p.act(["stop"]) : p.done()
    }
    MenuRow {
        text: "Indefinite"; glyph: ""
        current: p.st.state?.mode === "indefinite"
        onClicked: p.act(["start", "indefinite"])
    }
    Repeater {
        model: p.presets
        MenuRow {
            required property var modelData
            required property int index
            text: p.human(modelData); glyph: ""
            current: p.st.state?.mode === "timer" && p.st.state?.label === modelData
            onClicked: p.act(["start", "preset", String(index)])
        }
    }
    Heading { text: "Custom — 1h30m, 45m or until 18:00, Enter" }
    Field {
        Layout.leftMargin: Theme.padL; Layout.rightMargin: Theme.padR; Layout.topMargin: 2; Layout.bottomMargin: 8
        input.focus: true
        onAccepted: t => { t = t.trim(); if (t) p.act(t.includes(":") ? ["start", "until", t.replace(/^until\s+/, "")] : ["start", t]); }
    }
    Note { visible: p.error !== ""; error: true; text: p.error }
    Sep {}
    MenuRow {
        text: "Keep screen on"
        glyph: p.st.keep_display_on ? "" : ""
        glyphSlot: true
        onClicked: { const r = runC.createObject(p, { command: [p.caf, "display", "toggle"], done: () => p.status() }); r.running = true; p.error = ""; }
    }
    Item { implicitHeight: 4 }
}
