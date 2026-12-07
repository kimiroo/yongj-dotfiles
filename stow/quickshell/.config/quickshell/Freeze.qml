// Frozen screenshot (Super+Shift+S, started by ~/.config/screenshot/screenshot freeze).
// The script grabs the whole desktop the moment the key is pressed and calls `qs ipc call shot freeze`.
// Here that picture covers every monitor (the screen looks frozen: videos, tooltips, menus stay as they were),
// with the chooser at the top of the monitor under the mouse: Region / Window / Monitor / All screens
// (click or R W M A, Esc or a click outside = cancel).
//   Region, Monitor, All: cut from the frozen picture (`screenshot frozen`), so they show the moment of the key press.
//   Window: the cover goes away and a window is picked (slurp, `screenshot window`). Not covered by another
//   window: cut from the frozen picture too. Covered: taken on its own as before (its full content).
// Copies to the clipboard and saves (~/Pictures/Screenshots), like before.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.components

Scope {
    id: root
    property string image: ""          // the frozen desktop (one PNG for all monitors)
    property string mon: ""            // monitor under the mouse at the key press: the chooser goes there
    property int ox: 0                 // global position of the picture's top-left corner
    property int oy: 0
    property string focusId: ""        // the focused window at the key press (Window gives it the focus back)
    property int serial: 0             // same file every time: force Image to reload it
    property bool selecting: false     // Region: dragging a rectangle
    readonly property bool active: image !== ""
    readonly property string script: Quickshell.env("HOME") + "/.config/screenshot/screenshot"

    function close() { image = ""; selecting = false; }
    function run(args) { const img = image; close(); Quickshell.execDetached([script].concat(args(img))); }
    function take(mode) {
        if (mode === "region") { selecting = true; return; }
        if (mode === "window") { run(img => ["window", "--save", "--delay", "0.2", "--frozen", img].concat(root.focusId ? ["--focus", root.focusId] : [])); return; }
        const s = mode === "monitor" ? Quickshell.screens.find(x => x.name === root.mon) : null;
        run(img => ["frozen", img, s ? cut(s.x, s.y, s.width, s.height) : "all", "--save"]);
    }
    // a rectangle in global coordinates -> "x,y WxH" in the picture
    function cut(x, y, w, h) { return `${Math.round(x - ox)},${Math.round(y - oy)} ${Math.round(w)}x${Math.round(h)}`; }

    IpcHandler {
        target: "shot"
        function freeze(image: string, mon: string, ox: int, oy: int, focus: string): void {
            root.ox = ox; root.oy = oy; root.mon = mon; root.focusId = focus; root.selecting = false;
            root.serial++;
            root.image = image;
        }
        function cancel(): void { root.close(); }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            readonly property bool mine: modelData.name === root.mon
            visible: root.active
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore      // over the bar too
            color: "black"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "screenshot"     // Mango: no blur / animation (layer_rule)
            WlrLayershell.keyboardFocus: mine ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Image {
                anchors.fill: parent
                source: root.active ? "file://" + root.image + "?" + root.serial : ""
                sourceClipRect: Qt.rect(win.modelData.x - root.ox, win.modelData.y - root.oy,
                                        win.modelData.width, win.modelData.height)
                cache: false
                smooth: false
            }

            // ---- Region: drag a rectangle; outside it is dimmed (like slurp before) ----
            property point a: Qt.point(0, 0)
            property point b: Qt.point(0, 0)
            property bool dragging: false
            readonly property rect sel: Qt.rect(Math.min(a.x, b.x), Math.min(a.y, b.y), Math.abs(b.x - a.x), Math.abs(b.y - a.y))
            readonly property color dim: Qt.rgba(Theme.bg.r, Theme.bg.g, Theme.bg.b, 0.5)
            Item {
                anchors.fill: parent
                visible: root.selecting
                Rectangle { visible: !win.dragging; anchors.fill: parent; color: win.dim }
                Rectangle { visible: win.dragging; x: 0; y: 0; width: parent.width; height: win.sel.y; color: win.dim }
                Rectangle { visible: win.dragging; x: 0; y: win.sel.y + win.sel.height; width: parent.width; height: parent.height - y; color: win.dim }
                Rectangle { visible: win.dragging; x: 0; y: win.sel.y; width: win.sel.x; height: win.sel.height; color: win.dim }
                Rectangle { visible: win.dragging; x: win.sel.x + win.sel.width; y: win.sel.y; width: parent.width - x; height: win.sel.height; color: win.dim }
                Rectangle {
                    visible: win.dragging
                    x: win.sel.x - 2; y: win.sel.y - 2; width: win.sel.width + 4; height: win.sel.height + 4
                    color: "transparent"; border.width: 2; border.color: Theme.accent
                }
                Text {
                    visible: win.dragging
                    x: win.sel.x; y: win.sel.y + win.sel.height + 6
                    text: Math.round(win.sel.width) + " × " + Math.round(win.sel.height)
                    font.family: Theme.mono; font.pixelSize: Theme.small; color: Theme.fg
                    style: Text.Outline; styleColor: Theme.bg
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: root.selecting ? Qt.CrossCursor : Qt.ArrowCursor
                onPressed: m => {
                    if (!root.selecting) { root.close(); return; }      // click outside the chooser = cancel
                    win.a = win.b = Qt.point(m.x, m.y); win.dragging = true;
                }
                onPositionChanged: m => { if (win.dragging) win.b = Qt.point(m.x, m.y); }
                onReleased: {
                    if (!win.dragging) return;
                    win.dragging = false;
                    const r = win.sel;
                    if (r.width < 3 || r.height < 3) return;        // a click, not a drag: keep choosing
                    root.run(img => ["frozen", img, root.cut(win.modelData.x + r.x, win.modelData.y + r.y, r.width, r.height), "--save"]);
                }
            }
            Connections { target: root; function onSelectingChanged() { win.dragging = false; } }

            // ---- chooser, top center of the monitor under the mouse ----
            Rectangle {
                visible: win.mine && !root.selecting
                x: Math.round((parent.width - width) / 2); y: 8
                width: menu.width + 2; height: menu.implicitHeight + 2
                color: Theme.bg                     // solid: nothing is blurred behind this layer
                border.width: 1; border.color: Theme.border
                MouseArea { anchors.fill: parent }  // clicks inside never cancel
                ColumnLayout {
                    id: menu
                    x: 1; y: 1
                    width: Math.max(200, implicitWidth)    // rows wider than 200 (key letters) widen the box
                    spacing: 0
                    Repeater {
                        model: [["region", "Region", "R"], ["window", "Window", "W"],
                                ["monitor", "Monitor", "M"], ["all", "All screens", "A"]]
                        MenuRow {
                            required property var modelData
                            text: modelData[1]
                            trail: modelData[2]
                            trailMono: true
                            onClicked: root.take(modelData[0])
                        }
                    }
                }
            }

            Item {
                focus: true
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Escape) { root.close(); e.accepted = true; return; }
                    if (root.selecting) return;
                    const m = { R: "region", W: "window", M: "monitor", A: "all" }[e.text.toUpperCase()];
                    if (m) { root.take(m); e.accepted = true; }
                }
            }
        }
    }
}
