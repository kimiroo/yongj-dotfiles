// Last numbers of the CPU / GPU / memory popups (scripts/sysinfo), kept while the shell runs.
// The popup shows these at once (same layout as the fresh numbers, which replace them ~0.1 s later),
// so it opens immediately at its final size. Filled once at shell start (warm()), then by each refresh.
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: c
    property var data: ({})          // kind -> parsed JSON
    function store(kind, obj) { const d = Object.assign({}, data); d[kind] = obj; data = d; }

    property var todo: []
    function warm() { todo = ["cpu", "gpu", "mem"]; next(); }
    function next() {
        if (todo.length === 0) return;
        q.kind = todo[0]; todo = todo.slice(1);
        q.running = true;
    }
    Process {
        id: q
        property string kind: ""
        command: [Quickshell.env("HOME") + "/.config/quickshell/scripts/sysinfo", kind]
        stdout: StdioCollector {
            onStreamFinished: {
                try { if (!c.data[q.kind]) c.store(q.kind, JSON.parse(text)); } catch (e) {}
                Qt.callLater(c.next);
            }
        }
    }
}
