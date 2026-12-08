// Login screen (greetd greeter) - desktop-baseline.
// Runs as user "greetd" inside cage: `cage -s -- qs -p /etc/greetd/quickshell`.
// The greeter cannot read the home folder, so colors/fonts are copied from Theme.qml and
// the wallpaper comes from /etc/greetd/background.png (`wallpaper set` prints the sudo copy command).
// Preview without greetd: see README (GREETER_PREVIEW_ACTIVE=1 starts with the sign-in box shown).
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import QtQuick

ShellRoot {
    id: root

    // --- theme (copy of ~/.config/quickshell/Theme.qml) ---
    readonly property color bg: "#14161a"
    readonly property color surface: "#1c1f25"
    readonly property color border: "#2e333d"
    readonly property color fg: "#dfe3ea"
    readonly property color muted: "#8a919e"
    readonly property color accent: "#7ebae4"
    readonly property color accent2: "#5277c3"
    readonly property color urgent: "#e06c75"
    readonly property string font: "Pretendard JP Variable"
    readonly property string icons: "Font Awesome 7 Free"
    readonly property string monoFont: "CodexMono EA Nerd"
    // clock + user name in the monospace font (GREETER_MONO=1 to preview)
    readonly property bool mono: Quickshell.env("GREETER_MONO") === "1"
    readonly property string clockFont: mono ? monoFont : font
    readonly property string nameFont: mono ? monoFont : font

    // GREETER_SESSION: set by the NixOS greetd config (the script lives in the Nix store there)
    readonly property string sessionCmd: Quickshell.env("GREETER_SESSION") || "/usr/local/bin/mango-session"
    // the monitor for the clock and the sign-in box: GREETER_PRIMARY (port name, set by /usr/local/bin/greeter
    // from /etc/greetd/primary) -> a built-in laptop panel -> the biggest monitor
    readonly property string primary: Quickshell.env("GREETER_PRIMARY") || ""

    // --- users: normal accounts (uid 1000-59999) with a login shell ---
    property var users: []
    property int userIndex: 0
    readonly property string user: users.length ? users[userIndex] : ""
    property string message: ""
    property bool busy: false
    property string pending: ""   // the password, kept until greetd asks for it

    Process {
        running: true
        command: ["sh", "-c", "getent passwd | awk -F: '$3>=1000 && $3<60000 && $7 !~ /(nologin|false)$/ {print $1}'"]
        stdout: StdioCollector {
            onStreamFinished: root.users = text.split("\n").filter(u => u.length)
        }
    }

    function login(password) {
        if (!user || busy) return;
        if (!Greetd.available) { message = "greetd is not running (preview)"; return; }
        message = "";
        failed = false;
        busy = true;
        pending = password;
        Greetd.createSession(user);
    }

    // greetd ends the session itself after a wrong password: cancelling it again only got back
    // "unable to send message: Connection refused", which replaced "Wrong password"
    property bool failed: false
    function fail(text) {
        message = text;
        busy = false;
        pending = "";
    }

    Connections {
        target: Greetd
        function onAuthMessage(text, error, responseRequired, echoResponse) {
            if (responseRequired) {
                Greetd.respond(root.pending);
                root.pending = "";
            } else {
                if (error) root.message = text;
                Greetd.respond("");
            }
        }
        function onAuthFailure(text) { root.failed = true; root.fail("Wrong password"); }
        function onError(text) {
            if (root.failed) return;      // the leftover of a wrong password: keep "Wrong password"
            root.fail(text);
            if (Greetd.state !== GreetdState.Inactive) Greetd.cancelSession();
        }
        // busy stays true from here: the spinner keeps turning until the greeter is gone
        function onReadyToLaunch() { Greetd.launch([root.sessionCmd], [], true); }
        // greetd starts the session only once the greeter has exited (it waits up to 5 s, then kills it):
        // quit right away
        function onLaunched() { Qt.quit(); }
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Process { id: power }

    FloatingWindow {
        id: win
        color: root.bg
        visible: true

        // idle = only the wallpaper and the clock (like Windows); click or any key = dim + sign-in box
        property bool active: Quickshell.env("GREETER_PREVIEW_ACTIVE") === "1"
        function wake() { active = true; pw.forceActiveFocus(); idle.restart(); }
        function sleep() { active = false; pw.text = ""; root.message = ""; keys.forceActiveFocus(); }

        // back to idle after 30 s without input (not while signing in)
        Timer { id: idle; interval: 30000; onTriggered: if (!root.busy) win.sleep() }

        // cage shows this one window over all monitors (their bounding box). Every monitor gets the wallpaper
        // and the clock (like GNOME); the sign-in box + power buttons (`stage`) follow the mouse pointer's monitor.
        // Before the pointer moves: GREETER_PRIMARY -> a built-in laptop panel -> the biggest monitor
        readonly property real ox: Math.min(...Quickshell.screens.map(s => s.x))
        readonly property real oy: Math.min(...Quickshell.screens.map(s => s.y))
        readonly property var main: Quickshell.screens.find(s => root.primary && s.name === root.primary)
            || Quickshell.screens.find(s => /^(eDP|LVDS|DSI)/.test(s.name))
            || Quickshell.screens.reduce((a, b) => b.width * b.height > a.width * a.height ? b : a, Quickshell.screens[0])
        property var pointer: null      // the monitor under the mouse pointer, once it moved
        readonly property var here: pointer || main
        function track(mx, my) {
            const gx = mx + ox, gy = my + oy;
            const scr = Quickshell.screens.find(s => gx >= s.x && gx < s.x + s.width && gy >= s.y && gy < s.y + s.height);
            if (scr) pointer = scr;
        }

        Repeater {
            model: Quickshell.screens
            Item {
                required property var modelData
                x: modelData.x - win.ox; y: modelData.y - win.oy
                width: modelData.width; height: modelData.height
                clip: true
                Image {
                    anchors.fill: parent
                    source: "file:///etc/greetd/background.png"
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                // idle: a light shade so the clock reads; active: dark
                Rectangle {
                    anchors.fill: parent
                    color: root.bg
                    opacity: win.active ? 0.6 : 0.15
                    Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                }

                // --- clock ---
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height * 0.24
                    spacing: 2
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatTime(clock.date, "HH:mm")
                        color: root.fg
                        font { family: root.clockFont; pixelSize: 88; weight: root.mono ? Font.Normal : Font.Light }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDate(clock.date, "dddd, MMMM d")
                        color: root.fg
                        opacity: 0.85
                        font { family: root.font; pixelSize: 17 }
                    }
                }
            }
        }

        Item {
            id: keys
            anchors.fill: parent
            focus: !win.active
            // the first key also goes into the password box (except Escape/Enter/modifiers)
            Keys.onPressed: event => {
                win.wake();
                if (event.text.length && event.text.charCodeAt(0) >= 32) pw.insert(pw.cursorPosition, event.text);
                event.accepted = true;
            }
        }
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onPositionChanged: mouse => win.track(mouse.x, mouse.y)
            onPressed: mouse => { win.track(mouse.x, mouse.y); win.active ? idle.restart() : win.wake(); }
        }

        Item {
            id: stage
            x: win.here ? win.here.x - win.ox : 0
            y: win.here ? win.here.y - win.oy : 0
            width: win.here ? win.here.width : parent.width
            height: win.here ? win.here.height : parent.height

            // --- login (fades in when active) ---
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.56 + (win.active ? 0 : 12)
                spacing: 12
                opacity: win.active ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                Behavior on y { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.user
                    color: root.fg
                    font { family: root.nameFont; pixelSize: 19; weight: root.mono ? Font.Normal : Font.DemiBold }
                    // several accounts: click the name to switch
                    MouseArea {
                        anchors.fill: parent
                        enabled: root.users.length > 1
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.userIndex = (root.userIndex + 1) % root.users.length
                    }
                }

                Rectangle {
                    width: 280
                    height: 38
                    color: Qt.rgba(0.11, 0.12, 0.15, 0.85)
                    border.width: 1
                    border.color: pw.activeFocus ? root.accent : root.border

                    TextInput {
                        id: pw
                        anchors { left: parent.left; right: go.left; leftMargin: 12; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        echoMode: TextInput.Password
                        passwordCharacter: "●"
                        color: root.fg
                        selectionColor: root.accent2
                        font { family: root.font; pixelSize: 14; letterSpacing: 2 }
                        enabled: !root.busy
                        clip: true
                        onTextChanged: idle.restart()
                        onAccepted: { root.login(text); text = ""; }
                        Keys.onEscapePressed: win.sleep()
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !pw.text
                            text: root.busy ? "Signing in…" : "Password"
                            color: root.muted
                            font { family: root.font; pixelSize: 14 }
                        }
                    }

                    // signing in: a turning arc in place of the arrow
                    Canvas {
                        id: spinner
                        anchors { right: parent.right; rightMargin: 11; verticalCenter: parent.verticalCenter }
                        width: 16; height: 16
                        visible: root.busy
                        onPaint: {
                            const c = getContext("2d");
                            c.reset();
                            c.lineWidth = 2;
                            c.lineCap = "round";
                            c.strokeStyle = root.accent;
                            c.beginPath();
                            c.arc(8, 8, 6, 0, Math.PI * 1.5);
                            c.stroke();
                        }
                        RotationAnimator on rotation {
                            running: spinner.visible
                            from: 0; to: 360; duration: 800
                            loops: Animation.Infinite
                        }
                    }

                    Text {
                        id: go
                        visible: !root.busy
                        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        text: ""   // arrow-right
                        color: pw.text ? root.accent : root.muted
                        font { family: root.icons; pixelSize: 13; weight: Font.Black }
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
                    color: root.urgent
                    font { family: root.font; pixelSize: 12 }
                    height: 16
                }
            }

            // --- bottom right: session name + power ---
            Row {
                anchors { right: parent.right; bottom: parent.bottom; margins: 24 }
                spacing: 20

                Text {
                    text: "Mango"
                    color: root.muted
                    font { family: root.font; pixelSize: 13 }
                    anchors.verticalCenter: parent.verticalCenter
                }
                Repeater {
                    model: [
                        { glyph: "", cmd: ["systemctl", "reboot"] },     // rotate-right
                        { glyph: "", cmd: ["systemctl", "poweroff"] }    // power-off
                    ]
                    Text {
                        required property var modelData
                        text: modelData.glyph
                        color: area.containsMouse ? root.fg : root.muted
                        font { family: root.icons; pixelSize: 16; weight: Font.Black }
                        anchors.verticalCenter: parent.verticalCenter
                        MouseArea {
                            id: area
                            anchors.fill: parent
                            anchors.margins: -8
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { power.command = parent.modelData.cmd; power.running = true; }
                        }
                    }
                }
            }
        }

        Component.onCompleted: active ? wake() : keys.forceActiveFocus()
    }
}
