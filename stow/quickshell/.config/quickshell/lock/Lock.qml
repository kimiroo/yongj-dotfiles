// Lock screen (replaces gtklock): ext-session-lock + PAM. Same look as the login screen
// (/etc/greetd/quickshell in the repo's system/etc/greetd): idle = wallpaper + clock, click or any key =
// dim + password box, Esc or 30 s without input = idle again. Every monitor shows the clock (like GNOME);
// the password box is on the monitor under the mouse pointer (at lock time: Mango's cursor monitor).
//   lock:   ~/.config/quickshell/scripts/lock   (= qs ipc call lock lock, then waits until the screen is covered)
//   state:  $XDG_RUNTIME_DIR/quickshell-locked exists while locked, so a restarted Quickshell locks again
// If Quickshell dies while locked, Mango keeps the screen blank (the protocol never unlocks on a crash);
// systemd restarts Quickshell and the file above makes it lock again.
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import QtQuick
import qs

Scope {
    id: root

    readonly property string stateFile: Quickshell.env("XDG_RUNTIME_DIR") + "/quickshell-locked"
    readonly property string wallpaper: "file://" + Quickshell.env("HOME") + "/.local/share/wallpaper/current.png"
    property bool active: false     // the password box is shown (shared by every monitor)
    property bool busy: false
    property string message: ""
    property string pending: ""     // the password, kept until PAM asks for it
    property int serial: 0          // +1 on lock: each screen clears its box
    property string here: ""        // screen name with the password box (follows the pointer)
    property string typed: ""       // the password box text, shared: the box moves between monitors

    function lock() {
        if (sessionLock.locked) return;
        active = false; message = ""; busy = false; serial++;
        sessionLock.locked = true;
        typed = "";
        cursorMon.running = true;
        Quickshell.execDetached(["touch", stateFile]);
    }
    function unlock() {
        sessionLock.locked = false;
        active = false; busy = false; pending = "";
        Quickshell.execDetached(["rm", "-f", stateFile]);
    }
    function submit(password) {
        if (busy) return;
        if (!password) return;
        message = ""; busy = true; pending = password;
        if (!pam.start()) { busy = false; pending = ""; message = "Could not start PAM"; }
    }

    PamContext {
        id: pam
        // /etc/pam.d/login (password like a text login). Not a config folder of our own: PAM resolves
        // `include` inside that folder, so `auth include login` there found nothing and every password failed.
        config: "login"
        onPamMessage: {
            if (responseRequired) { respond(root.pending); root.pending = ""; }
            else if (messageIsError) root.message = message;
        }
        onCompleted: result => {
            root.busy = false; root.pending = "";
            if (result === PamResult.Success) root.unlock();
            else root.message = "Wrong password";
        }
        onError: error => {
            root.busy = false; root.pending = "";
            root.message = "Error: " + PamError.toString(error);
        }
    }

    // the monitor under the mouse when locking: mmsg get cursorpos -> {"monitor": "DP-1", ...}
    Process {
        id: cursorMon
        command: ["mmsg", "get", "cursorpos"]
        stdout: StdioCollector {
            onStreamFinished: { try { root.here = JSON.parse(text).monitor || root.here; } catch (e) {} }
        }
    }

    // locked before Quickshell restarted -> lock again
    Process {
        running: true
        command: ["test", "-e", root.stateFile]
        onExited: code => { if (code === 0) root.lock(); }
    }

    IpcHandler {
        target: "lock"
        function lock(): void { root.lock(); }
        // true once Mango confirms every screen is covered
        function isLocked(): bool { return sessionLock.secure; }
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    // back to idle after 30 s without input (not while checking)
    Timer { id: idle; interval: 30000; onTriggered: if (!root.busy) { root.active = false; root.message = ""; } }

    WlSessionLock {
        id: sessionLock

        WlSessionLockSurface {
            id: surface
            color: Theme.bg

            function wake() { root.active = true; pw.forceActiveFocus(); idle.restart(); }
            function sleep() { root.active = false; root.message = ""; root.typed = ""; keys.forceActiveFocus(); }
            readonly property bool mine: !!screen && (root.here === screen.name || (!root.here && screen === Quickshell.screens[0]))

            Connections {
                target: root
                function onSerialChanged() { keys.forceActiveFocus(); }
                function onActiveChanged() { if (root.active) pw.forceActiveFocus(); else { root.typed = ""; keys.forceActiveFocus(); } }
            }

            Image {
                anchors.fill: parent
                source: root.wallpaper
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            Rectangle {
                anchors.fill: parent
                color: Theme.bg
                opacity: root.active ? 0.6 : 0.15
                Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
            }

            Item {
                id: keys
                anchors.fill: parent
                focus: true
                // keys land here when this monitor has no visible box (keyboard focus is on another monitor
                // than the pointer) or while idle: edit root.typed directly. The first key also goes in.
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) surface.sleep();
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        if (root.active) { const t = root.typed; root.typed = ""; root.submit(t); }
                        else surface.wake();
                    } else if (event.key === Qt.Key_Backspace) { surface.wake(); root.typed = root.typed.slice(0, -1); }
                    else {
                        surface.wake();
                        if (event.text.length && event.text.charCodeAt(0) >= 32) root.typed += event.text;
                    }
                    event.accepted = true;
                }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onPositionChanged: root.here = surface.screen.name
                onPressed: { root.here = surface.screen.name; root.active ? idle.restart() : surface.wake(); }
            }

            // --- clock ---
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.24
                spacing: 2
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatTime(clock.date, "HH:mm")
                    color: Theme.fg
                    font { family: Theme.font; pixelSize: 88; weight: Font.Light }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDate(clock.date, "dddd, MMMM d")
                    color: Theme.fg
                    opacity: 0.85
                    font { family: Theme.font; pixelSize: 17 }
                }
            }

            // --- password (fades in when active) ---
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.56 + (root.active && surface.mine ? 0 : 12)
                spacing: 12
                opacity: root.active && surface.mine ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                Behavior on y { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Quickshell.env("USER")
                    color: Theme.fg
                    font { family: Theme.font; pixelSize: 19; weight: Font.DemiBold }
                }

                Rectangle {
                    width: 280
                    height: 38
                    color: Qt.rgba(0.11, 0.12, 0.15, 0.85)
                    border.width: 1
                    border.color: pw.activeFocus ? Theme.accent : Theme.border

                    TextInput {
                        id: pw
                        anchors { left: parent.left; right: go.left; leftMargin: 12; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        echoMode: TextInput.Password
                        passwordCharacter: "●"
                        color: Theme.fg
                        selectionColor: Theme.accent2
                        font { family: Theme.font; pixelSize: 14; letterSpacing: 2 }
                        readOnly: root.busy
                        clip: true
                        // the text lives in root.typed (one password for every monitor's box)
                        text: root.typed
                        onTextChanged: { if (text !== root.typed) root.typed = text; idle.restart(); }
                        onAccepted: { const t = text; root.typed = ""; root.submit(t); }
                        Keys.onEscapePressed: surface.sleep()
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !pw.text
                            text: root.busy ? "Checking…" : "Password"
                            color: Theme.muted
                            font { family: Theme.font; pixelSize: 14 }
                        }
                    }

                    Text {
                        id: go
                        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        text: ""   // arrow-right
                        color: pw.text ? Theme.accent : Theme.muted
                        font { family: Theme.icons; pixelSize: 13; weight: Font.Black }
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -8
                            cursorShape: Qt.PointingHandCursor
                            onClicked: pw.accepted()
                        }
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.message
                    color: Theme.urgent
                    font { family: Theme.font; pixelSize: 12 }
                    height: 16
                }
            }

            // bottom right: what this is
            Text {
                anchors { right: parent.right; bottom: parent.bottom; margins: 24 }
                text: ""   // lock
                color: Theme.muted
                font { family: Theme.icons; pixelSize: 16; weight: Font.Black }
            }
        }
    }
}
