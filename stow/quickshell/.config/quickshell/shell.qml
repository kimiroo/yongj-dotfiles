// desktop-baseline shell (Quickshell). For now: the bar popups, opened over IPC:
//   qs ipc call popups toggle <name> <arg>     (~/.config/shell-popups/open routes here)
//   qs ipc call popups close
// One popup at a time; the same request again closes it; another request replaces it.
// A popup is a transparent full-screen layer (below the bar) with one bordered panel; click outside or Esc closes.
// Popup files: popups/<Name>.qml (listed in `popups` below) with `property string arg`, `property string corner`,
// `signal done()` and optionally `property int panelWidth` (minimum width).
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs
import qs.popups

ShellRoot {
    id: root

    // name -> component (popups/*.qml). Each sets its corner: left / right (top corners) /
    // cursor (centered under the mouse) / top (top center of the screen)
    readonly property var popups: ({
        "app-menu": appMenu, "volume": volume, "bluetooth": bluetooth, "network": network, "media": media,
        "sysinfo": sysinfo, "power": power, "caffeine": caffeine, "screenshot": screenshot
    })
    Component { id: appMenu; AppMenu {} }
    Component { id: volume; Volume {} }
    Component { id: bluetooth; Bluetooth {} }
    Component { id: network; Network {} }
    Component { id: media; Media {} }
    Component { id: sysinfo; SysInfo {} }
    Component { id: power; Power {} }
    Component { id: caffeine; Caffeine {} }
    Component { id: screenshot; Screenshot {} }
    property string current: ""     // "name arg" of the open popup
    property string name: ""
    property string arg: ""
    property var screen: null
    property real cursorX: 0        // pointer x on that screen
    property string pending: ""
    // the app list fills in asynchronously on first use: start it at shell startup
    readonly property int appCount: DesktopEntries.applications.values.length

    function toggle(name, arg) {
        if (!(name in popups)) return false;
        const key = name + " " + arg;
        if (current === key) { current = ""; return true; }
        pending = key;
        where.running = true;        // find the monitor + x under the mouse, then open
        return true;
    }

    // mmsg get cursorpos -> {"x":..,"y":..,"monitor":"DP-1"} (global coordinates)
    Process {
        id: where
        command: ["mmsg", "get", "cursorpos"]
        stdout: StdioCollector {
            onStreamFinished: {
                let c = null;
                try { c = JSON.parse(text); } catch (e) {}
                const scr = c ? Quickshell.screens.find(s => s.name === c.monitor) : null;
                root.screen = scr || Quickshell.screens[0];
                root.cursorX = c && scr ? c.x - scr.x : root.screen.width / 2;
                const parts = root.pending.split(" ");
                root.name = parts[0];
                root.arg = parts.slice(1).join(" ");
                root.current = "";       // recreate the window (other screen / other popup)
                root.current = root.pending;
            }
        }
    }

    IpcHandler {
        target: "popups"
        function toggle(name: string, arg: string): bool { return root.toggle(name, arg); }
        function close(): void { root.current = ""; }
    }

    // clicks on the other monitors close the popup too (the popup window covers only its own monitor)
    Variants {
        model: root.current !== "" ? Quickshell.screens.filter(s => s !== root.screen) : []
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "shell-popup"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            MouseArea { anchors.fill: parent; onPressed: root.current = "" }
        }
    }

    LazyLoader {
        active: root.current !== ""
        PanelWindow {
            id: win
            screen: root.screen
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "shell-popup"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            // click outside the panel = close
            MouseArea { anchors.fill: parent; onPressed: root.current = "" }

            Rectangle {
                id: frame
                readonly property string corner: content.item ? content.item.corner : "cursor"
                // ownFrame: the popup draws its own boxes (app menu + submenu); no border, clicks between them close
                readonly property bool own: content.item?.ownFrame ?? false
                // shown only when complete: the popup's data is in (`loaded`, if it has one; at most 1.5 s)
                // and one layout pass is done -> no small box growing into the full panel
                property bool ready: false
                readonly property bool loaded: content.item ? (content.item.loaded ?? true) : false
                property bool timedOut: false
                visible: ready && (loaded || timedOut)
                onLoadedChanged: if (loaded) { ready = false; Qt.callLater(() => frame.ready = true); }
                Timer { interval: 1500; running: true; onTriggered: frame.timedOut = true }
                width: Math.max(content.item ? content.item.implicitWidth : 0, content.item?.panelWidth ?? 0) + 2
                height: content.implicitHeight + 2
                x: corner === "left" ? 0
                   : corner === "right" ? win.width - width
                   : corner === "top" ? (win.width - width) / 2
                   : Math.round(Math.max(6, Math.min(root.cursorX - width / 2, win.width - width - 6)))
                y: corner === "top" ? 8 : 0
                color: own ? "transparent" : Theme.bg
                border.width: own ? 0 : 1
                border.color: Theme.border
                MouseArea { anchors.fill: parent; enabled: !frame.own }   // clicks inside never close
                Loader {
                    id: content
                    x: 1; y: 1
                    width: frame.width - 2
                    focus: true
                    sourceComponent: root.popups[root.name]
                    onLoaded: {
                        if ("maxHeight" in item) item.maxHeight = Qt.binding(() => win.height);
                        item.arg = root.arg;
                        item.done.connect(() => root.current = "");
                        item.forceActiveFocus();
                        Qt.callLater(() => frame.ready = true);   // after the first layout pass
                    }
                }
            }
            Shortcut { sequence: "Escape"; onActivated: root.current = "" }
        }
    }
}
