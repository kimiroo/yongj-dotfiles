// One popup panel inside a popup window (shell.qml keeps two per screen: double buffering).
// load() builds the popup hidden; once it is complete (its data is in: `loaded`, at most 1.5 s, and the
// layout has settled for a frame) `ready` turns true and whenReady() lets the window swap it in, in one go.
// So the screen never shows a half-built panel: no empty or small box, no flash when switching popups.
import QtQuick
import qs

Rectangle {
    id: slot
    property var popups: ({})       // name -> Component
    property real winWidth: 0
    property real winHeight: 0
    property real cursorX: 0        // pointer x on this screen when it was opened
    property bool ready: false
    property bool timedOut: false
    property var whenReady: null   // (not "onReady": on<Name> means a signal handler in QML)
    signal closeRequested()
    readonly property var item: content.item
    readonly property string corner: item ? item.corner : "cursor"
    // ownFrame: the popup draws its own boxes (app menu + submenu): no border, clicks between them close
    readonly property bool own: item?.ownFrame ?? false
    readonly property bool loaded: item ? (item.loaded ?? true) : false

    function load(name, arg, cx, readyCb) {
        clear();
        cursorX = cx;
        whenReady = readyCb;
        content.arg = arg;
        content.sourceComponent = popups[name];
        timeout.restart();
    }
    function clear() {
        ready = false; timedOut = false; whenReady = null;
        settle.stop(); timeout.stop();
        content.sourceComponent = undefined;
    }
    function check() { if (!ready && item && (loaded || timedOut)) settle.restart(); }
    onLoadedChanged: check()
    onTimedOutChanged: check()
    Timer { id: timeout; interval: 1500; onTriggered: slot.timedOut = true }
    // one more frame for the layout to settle after the data came in
    Timer {
        id: settle; interval: 16
        onTriggered: {
            slot.ready = true;
            // through the Loader (a focus scope): the popup's own `focus: true` item gets the keys - the search
            // field of the launcher / app menu / clipboard. (item.forceActiveFocus() took it from the field:
            // typing did nothing until the field was clicked.)
            content.forceActiveFocus();
            if (slot.whenReady) slot.whenReady();
        }
    }

    visible: ready
    width: Math.max(item ? item.implicitWidth : 0, item?.panelWidth ?? 0) + 2
    height: content.implicitHeight + 2
    x: corner === "left" ? 0
       : corner === "right" ? winWidth - width
       : corner === "top" || corner === "spot" ? (winWidth - width) / 2
       : Math.round(Math.max(6, Math.min(cursorX - width / 2, winWidth - width - 6)))
    // spot: the launcher, centered a bit above the middle (Spotlight / PowerToys Run); top: top center, under the bar
    y: corner === "spot" ? Math.round(winHeight * 0.18) : 0
    color: own ? "transparent" : Theme.bg
    border.width: own ? 0 : 1
    border.color: Theme.border
    MouseArea { anchors.fill: parent; enabled: !slot.own }   // clicks inside never close

    Loader {
        id: content
        property string arg: ""
        x: 1; y: 1
        width: slot.width - 2
        onLoaded: {
            if ("maxHeight" in item) item.maxHeight = Qt.binding(() => slot.winHeight);
            item.arg = arg;
            item.done.connect(() => slot.closeRequested());
            slot.check();
        }
    }
}
