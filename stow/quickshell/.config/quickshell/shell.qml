// desktop-baseline shell (Quickshell): the top bar (Bar.qml, one per monitor) and its popups.
// Popups open from the bar or over IPC:
//   qs ipc call popups toggle <name> <arg>
//   qs ipc call popups close
// Keys (Mango): Super+Space launcher, Super+V clipboard, Super+Shift+N notifications,
// Super+Shift+Escape power-menu, Super+Shift+S screenshot.
// One popup at a time; the same request again closes it; another request replaces it.
// While a popup is open every screen has a transparent full-screen layer (below the bar): clicking any of
// them or Esc closes it. The windows stay while you switch popups; each holds two panel slots and a new popup
// is built hidden in the spare one, then swapped in once complete (components/PopupSlot.qml).
// Popup files: popups/<Name>.qml (listed in `popups` below) with `property string arg`, `property string corner`,
// `signal done()` and optionally `property int panelWidth` (minimum width).
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import qs
import qs.components
import qs.popups
import qs.lock

ShellRoot {
    id: root

    // name -> component (popups/*.qml). Each sets its corner: left / right (top corners) /
    // cursor (centered under the mouse) / top (top center, under the bar) / spot (launcher spot)
    readonly property var popups: ({
        "app-menu": appMenu, "volume": volume, "bluetooth": bluetooth, "network": network, "media": media,
        "sysinfo": sysinfo, "power": power, "caffeine": caffeine, "tray-menu": trayMenu,
        "launcher": launcher, "display": display, "clipboard": clipboard, "notifications": notifications,
        "power-menu": powerMenu, "battery": battery
    })
    Component { id: appMenu; AppMenu {} }
    Component { id: volume; Volume {} }
    Component { id: bluetooth; Bluetooth {} }
    Component { id: network; Network {} }
    Component { id: media; Media {} }
    Component { id: sysinfo; SysInfo {} }
    Component { id: power; Power {} }
    Component { id: caffeine; Caffeine {} }
    Component { id: trayMenu; TrayMenu {} }
    Component { id: launcher; Launcher {} }
    Component { id: display; Display {} }
    Component { id: clipboard; Clipboard {} }
    Component { id: notifications; Notifications {} }
    Component { id: powerMenu; PowerMenu {} }
    Component { id: battery; Battery {} }

    // notification daemon (Notifs.qml, replaces swaync) + its toasts; touching Notifs starts the server
    readonly property int notifCount: Notifs.count
    Toasts {}
    Freeze {}      // Super+Shift+S: frozen screenshot chooser
    // volume / brightness OSD (bottom center); the volume popup shows its own slider
    Osd { suppressVolume: root.current.startsWith("volume ") }

    // Bluetooth pairing questions (BtAgent.qml, `qs ipc call bt ...` from scripts/bt-agent); touching it starts
    // the IPC handler. A question while the Bluetooth popup is closed opens it
    Connections {
        target: BtAgent
        function onWantPopup() { if (root.current !== "bluetooth ") root.toggle("bluetooth", ""); }
    }

    // the lock screen (replaces gtklock): qs ipc call lock lock / scripts/lock
    Lock {}

    // the bar on every monitor
    Variants {
        model: Quickshell.screens
        Bar {
            required property var modelData
            screen: modelData
            onOpenPopup: (name, arg) => root.toggle(name, arg)
        }
    }
    // `qs ipc call bar refresh`: re-read caffeine now (called by the caffeine script after a change)
    IpcHandler {
        target: "wallpaper"
        function changed(): void { Wallpaper.changed(); }   // called by `wallpaper set`
    }
    IpcHandler {
        target: "bar"
        function refresh(): void { BarData.refresh(); }
    }
    property string current: ""     // "name arg" of the open popup
    property string name: ""
    property string arg: ""
    property var screen: null
    property real cursorX: 0        // pointer x on that screen
    property string pending: ""
    property int serial: 0          // +1 per open request: the window on `screen` loads it
    // Closed -> keyboard focus back to a window (Mango would wait for pointer motion; scripts/refocus):
    // the window that had it when the popup opened (Esc, a choice made in the popup - a clipboard paste
    // must land there), or the one under the mouse after a click outside the popup (closeAtPointer()).
    property string prevClient: ""  // Mango client id focused when the popup opened
    property bool toPointer: false
    function closeAtPointer() { toPointer = true; current = ""; }
    onCurrentChanged: {
        if (current !== "") return;
        Quickshell.execDetached([Quickshell.env("HOME") + "/.config/quickshell/scripts/refocus"]
            .concat(toPointer || prevClient === "" ? [] : [prevClient]));
        toPointer = false;
    }
    // Quickshell's own "config reloaded" notice (top left): not after a successful reload - files here are
    // reloaded often and the notice stayed while the pointer was over it. A failed reload still shows it.
    Connections {
        target: Quickshell
        function onReloadCompleted() { Quickshell.inhibitReloadPopup(); }
    }

    // the app list fills in asynchronously on first use: start it at shell startup
    readonly property int appCount: DesktopEntries.applications.values.length
    // app icons: load every app's icon once at startup (in the background) and keep them referenced, so Qt's
    // image cache always has them - a category opened for the first time used to stall while its icons loaded.
    // Same URL + size as components/MenuRow.qml (iconPath, 18 px), or the cache would not match.
    Item {
        visible: false
        Repeater {
            model: DesktopEntries.applications
            IconImage {
                required property var modelData
                source: Quickshell.iconPath(modelData.icon, true)
                implicitSize: 18
                asynchronous: true
            }
        }
    }
    // CPU/GPU/memory popups open with the last numbers: get a first set now
    Component.onCompleted: SysCache.warm()

    function toggle(name, arg) {
        if (!(name in popups)) return false;
        const key = name + " " + arg;
        if (current === key) { current = ""; return true; }
        pending = key;
        where.running = true;        // find the monitor + x under the mouse, then open
        return true;
    }

    // mmsg get cursorpos -> {"x":..,"y":..,"monitor":"DP-1"} (global coordinates), then the focused window
    Process {
        id: where
        command: ["sh", "-c", "mmsg get cursorpos; echo; mmsg get focusing-client"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n").filter(x => x.trim() !== "");
                let c = null, f = null;
                try { c = JSON.parse(lines[0]); } catch (e) {}
                try { f = JSON.parse(lines[1]); } catch (e) {}
                // only when nothing was open: switching popups keeps the window from before the first one
                if (root.current === "") root.prevClient = f && f.id !== undefined ? String(f.id) : "";
                const scr = c ? Quickshell.screens.find(s => s.name === c.monitor) : null;
                root.screen = scr || Quickshell.screens[0];
                root.cursorX = c && scr ? c.x - scr.x : root.screen.width / 2;
                const parts = root.pending.split(" ");
                root.name = parts[0];
                root.arg = parts.slice(1).join(" ");
                root.current = root.pending;
                root.serial++;
            }
        }
    }

    IpcHandler {
        target: "popups"
        function toggle(name: string, arg: string): bool { return root.toggle(name, arg); }
        function close(): void { root.current = ""; }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            readonly property bool mine: root.current !== "" && root.screen === modelData
            visible: root.current !== ""
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "shell-popup"
            WlrLayershell.keyboardFocus: mine ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            // click outside the panel (on any screen) = close
            MouseArea { anchors.fill: parent; onPressed: root.closeAtPointer() }
            Shortcut { sequence: "Escape"; onActivated: root.current = "" }

            property int front: 0    // which slot is on screen
            readonly property var slots: [s0, s1]
            PopupSlot { id: s0; popups: root.popups; winWidth: win.width; winHeight: win.height; onCloseRequested: root.current = "" }
            PopupSlot { id: s1; popups: root.popups; winWidth: win.width; winHeight: win.height; onCloseRequested: root.current = "" }

            function clearAll() { s0.clear(); s1.clear(); }
            onMineChanged: if (!mine) clearAll()
            Connections {
                target: root
                function onSerialChanged() {
                    if (!win.mine) { win.clearAll(); return; }
                    const back = win.front === 0 ? 1 : 0;
                    // the old popup goes right away (a new request dismisses it first); the new one is
                    // built hidden in the spare slot and shown once complete
                    win.slots[win.front].clear();
                    win.slots[back].load(root.name, root.arg, root.cursorX, () => win.front = back);
                }
            }
        }
    }
}
