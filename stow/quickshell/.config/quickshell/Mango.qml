// Mango state for the bar: `mmsg watch all-monitors` (one JSON line per change) -> per-monitor tags,
// layout, focused window. mon("DP-1") = that monitor's object (see `mmsg get monitor DP-1`).
// `mmsg watch focusing-client` -> fullscreen (the focused window is really fullscreen: notifications stay quiet).
// `mmsg watch keymode` -> keymode ("default", or "adjust" while Super+R adjust mode is on: the bar shows it).
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: m
    property var monitors: ({})     // name -> monitor JSON
    property string keymode: "default"
    property bool fullscreen: false
    function mon(name) { return monitors[name] ?? null; }

    // run a dispatch on a given monitor (view/layout act on the focused monitor, so focus it first)
    function onMonitor(name, ...dispatch) {
        Quickshell.execDetached(["sh", "-c", 'mmsg dispatch "focusmon,$1" >/dev/null && shift && mmsg dispatch "$@" >/dev/null',
                                 "sh", name, ...dispatch]);
    }

    Process {
        id: watch
        running: true
        command: ["mmsg", "watch", "all-monitors"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    const d = {};
                    for (const x of JSON.parse(line).monitors) d[x.name] = x;
                    m.monitors = d;
                } catch (e) {}
            }
        }
        // Mango restarted / stream ended: try again
        onRunningChanged: if (!running) retry.start()
    }
    Timer { id: retry; interval: 2000; onTriggered: watch.running = true }

    Process {
        id: keys
        running: true
        command: ["mmsg", "watch", "keymode"]
        stdout: SplitParser {
            onRead: line => { try { m.keymode = JSON.parse(line).keymode || "default"; } catch (e) {} }
        }
        onRunningChanged: if (!running) keysRetry.start()
    }
    Timer { id: keysRetry; interval: 2000; onTriggered: keys.running = true }

    Process {
        id: focusWatch
        running: true
        command: ["mmsg", "watch", "focusing-client"]
        stdout: SplitParser {
            // fake fullscreen keeps its tile (bar and toasts visible), so it doesn't count
            onRead: line => { try { const c = JSON.parse(line); m.fullscreen = !!c.is_fullscreen && !c.is_fakefullscreen; } catch (e) {} }
        }
        onRunningChanged: if (!running) focusRetry.start()
    }
    Timer { id: focusRetry; interval: 2000; onTriggered: focusWatch.running = true }
}
