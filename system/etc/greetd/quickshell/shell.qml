// Login screen (greetd greeter) - desktop-baseline.
// Runs as user "greetd" inside cage: `cage -s -- qs -p /etc/greetd/quickshell`.
// The greeter cannot read the home folder, so colors/fonts are copied from Theme.qml and
// the wallpaper comes from /etc/greetd/background.png (`wallpaper set` prints the sudo copy command).
// Preview without greetd: GREETER_PREVIEW=1 (login is not available, the screen just draws).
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

    readonly property string sessionCmd: "/usr/local/bin/mango-session"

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
        busy = true;
        pending = password;
        Greetd.createSession(user);
    }

    function fail(text) {
        message = text;
        busy = false;
        pending = "";
        if (Greetd.state !== GreetdState.Inactive) Greetd.cancelSession();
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
        function onAuthFailure(text) { root.fail("Wrong password"); }
        function onError(text) { root.fail(text); }
        function onReadyToLaunch() { Greetd.launch([root.sessionCmd]); }
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Process { id: power }

    FloatingWindow {
        id: win
        color: root.bg
        visible: true

        Image {
            anchors.fill: parent
            source: "file:///etc/greetd/background.png"
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
        // darken toward the bottom so the text stays readable on any wallpaper
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0.08, 0.09, 0.10, 0.25) }
                GradientStop { position: 1.0; color: Qt.rgba(0.08, 0.09, 0.10, 0.75) }
            }
        }

        // --- clock ---
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.22
            spacing: 4
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(clock.date, "HH:mm")
                color: root.fg
                font { family: root.font; pixelSize: 112; weight: Font.Light }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(clock.date, "dddd, MMMM d")
                color: root.fg
                opacity: 0.85
                font { family: root.font; pixelSize: 20 }
            }
        }

        // --- login ---
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.58
            spacing: 14

            Text {
                id: name
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.user
                color: root.fg
                font { family: root.font; pixelSize: 22; weight: Font.DemiBold }
                // several accounts: click the name to switch
                MouseArea {
                    anchors.fill: parent
                    enabled: root.users.length > 1
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: root.userIndex = (root.userIndex + 1) % root.users.length
                }
            }

            Rectangle {
                width: 320
                height: 42
                color: Qt.rgba(0.11, 0.12, 0.15, 0.85)
                border.width: 1
                border.color: pw.activeFocus ? root.accent : root.border

                TextInput {
                    id: pw
                    anchors { left: parent.left; right: go.left; leftMargin: 14; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    echoMode: TextInput.Password
                    passwordCharacter: "●"
                    color: root.fg
                    selectionColor: root.accent2
                    font { family: root.font; pixelSize: 15; letterSpacing: 2 }
                    focus: true
                    enabled: !root.busy
                    clip: true
                    onAccepted: { root.login(text); text = ""; }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !pw.text && !pw.inputMethodComposing
                        text: root.busy ? "Signing in…" : "Password"
                        color: root.muted
                        font { family: root.font; pixelSize: 15 }
                    }
                }

                Text {
                    id: go
                    anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    text: ""   // arrow-right
                    color: pw.text ? root.accent : root.muted
                    font { family: root.icons; pixelSize: 14; weight: Font.Black }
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
                font { family: root.font; pixelSize: 13 }
                height: 18
            }
        }

        // --- bottom right: session name + power ---
        Row {
            anchors { right: parent.right; bottom: parent.bottom; margins: 28 }
            spacing: 22

            Text {
                text: "Mango"
                color: root.muted
                font { family: root.font; pixelSize: 14 }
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
                    font { family: root.icons; pixelSize: 18; weight: Font.Black }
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
}
