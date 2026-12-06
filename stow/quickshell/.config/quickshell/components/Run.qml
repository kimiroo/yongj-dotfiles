// Run a command in the background: Run.start(parent, ["cmd", ...], done(ok, stdout), stdin)
// stdin (optional) is written as one line, then closed (passwords never go on argv).
import QtQuick
import Quickshell.Io

Process {
    id: pr
    property var done: null
    property string input: ""
    stdinEnabled: input !== ""
    stdout: StdioCollector { id: out }
    onStarted: if (input !== "") { write(input + "\n"); stdinEnabled = false; }
    onExited: code => { if (done) done(code === 0, out.text); pr.destroy(); }
}
