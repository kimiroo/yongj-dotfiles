// Power actions, one list for every place that offers them: the bar's power popup (popups/Power.qml),
// the keyboard power menu (popups/PowerMenu.qml), the launcher and the app menu ("Power" at the bottom).
// Same label, icon and order everywhere. Only what this machine can do: ~/.config/power/power init (Mango
// exec_once, at login) asks logind and writes $XDG_RUNTIME_DIR/power-caps; this reads it.
// run(id) -> `~/.config/power/power <id>` (the script does the actual work).
// (Before 12-07 the launcher found them through generated power-*.desktop files; those are gone.)
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: s
    readonly property string script: Quickshell.env("HOME") + "/.config/power/power"
    property var caps: ({})
    // group: separators go between groups (bar popup); cap: logind Can* (null = always);
    // danger: red icon on hover; key: the keyboard menu's letter; words: extra search words
    readonly property var all: [
        { id: "lock", label: "Lock", glyph: "", group: 0, cap: null, danger: false, key: "L", words: "screen" },
        { id: "logout", label: "Log out", glyph: "", group: 0, cap: null, danger: false, key: "E", words: "exit quit session sign out" },
        { id: "suspend", label: "Suspend", glyph: "", group: 1, cap: "Suspend", danger: false, key: "S", words: "sleep" },
        { id: "hibernate", label: "Hibernate", glyph: "", group: 1, cap: "Hibernate", danger: false, key: "H", words: "" },
        { id: "reboot", label: "Reboot", glyph: "", group: 2, cap: "Reboot", danger: true, key: "R", words: "restart" },
        { id: "poweroff", label: "Power off", glyph: "", group: 2, cap: "PowerOff", danger: true, key: "P", words: "shutdown shut down turn off" },
    ]
    readonly property var available: all.filter(a => a.cap === null || caps[a.cap] === "yes")

    function run(id) { Quickshell.execDetached([script, id]); }
    // for search: label + id + words, lower case
    function text(a) { return (a.label + " " + a.id + " " + a.words + " power").toLowerCase(); }

    FileView {
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/power-caps"
        printErrors: false
        watchChanges: true                 // `power init` again (e.g. after the hibernate setup) -> updated
        onFileChanged: reload()
        onLoaded: {
            const c = {};
            for (const l of text().split("\n")) { const kv = l.split("="); if (kv.length === 2) c[kv[0]] = kv[1].trim(); }
            s.caps = c;
        }
    }
}
