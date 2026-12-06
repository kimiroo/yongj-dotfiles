// Data shared by the bars on every monitor: numbers (scripts/barstat), caffeine, GTK mode (notifications: Notifs.qml).
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: d
    readonly property string home: Quickshell.env("HOME")

    // {"cpu", "mem", "gpu", "net": {...}} every 2 s
    property var stats: null
    Process {
        id: stat
        running: true
        command: [d.home + "/.config/quickshell/scripts/barstat"]
        stdout: SplitParser { onRead: line => { try { d.stats = JSON.parse(line); } catch (e) {} } }
        onRunningChanged: if (!running) statRetry.start()
    }
    Timer { id: statRetry; interval: 3000; onTriggered: stat.running = true }

    // caffeine: {"text", "class", "tooltip"}; refreshed every 30 s and on `qs ipc call bar refresh`
    // (the caffeine script calls that after each change)
    property var caffeine: null
    function refresh() { caf.running = true; }
    Process {
        id: caf
        running: true
        command: [d.home + "/.config/caffeine/caffeine", "waybar"]
        stdout: StdioCollector { onStreamFinished: { try { d.caffeine = JSON.parse(text); } catch (e) {} } }
    }
    Timer { interval: 30000; repeat: true; running: true; onTriggered: d.refresh() }

    // GTK light/dark (gtk-mode): follows gsettings directly
    property bool dark: false
    Process {
        running: true
        command: ["sh", "-c", "gsettings get org.gnome.desktop.interface color-scheme; exec gsettings monitor org.gnome.desktop.interface color-scheme"]
        stdout: SplitParser { onRead: line => d.dark = line.includes("prefer-dark") }
    }
}
