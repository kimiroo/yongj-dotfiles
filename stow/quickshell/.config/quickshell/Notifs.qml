// Notification daemon (replaces swaync): owns org.freedesktop.Notifications while the shell runs.
// Every notification is kept (tracked) for the center (popups/Notifications.qml) until dismissed there;
// new ones also show as a toast (Toasts.qml) unless Do Not Disturb is on or the focused window is fullscreen
// (a game or a video; Mango.fullscreen) - critical ones always do.
// DND is kept across restarts in ~/.local/state/quickshell/dnd.
// Sound: each toast plays sounds/normal.oga (critical: critical.oga) through canberra-gtk-play - the same for every
// app (sounds apps ask for are ignored). None when DND (or fullscreen) hides the toast, when the app says suppress-sound
// (it plays its own), or for apps in quietApps below.
pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: n
    // newest first; transient ones (OSD-like) only toast, they are not kept in the center
    readonly property var list: server.trackedNotifications.values.filter(x => !x.transient).reverse()
    readonly property int count: list.length
    property bool dnd: false
    // no toasts / sounds (except critical): DND, or automatically while a fullscreen window has the focus
    readonly property bool quiet: dnd || Mango.fullscreen
    onQuietChanged: if (quiet) hideNormalToasts()
    function hideNormalToasts() { for (const x of toasts) if (x.urgency !== NotificationUrgency.Critical) hideToast(x); }
    property var toasts: []        // notifications showing as a toast now (newest first)
    // the same, minus ones already closed (by the app, or dismissed in the center)
    readonly property var shownToasts: toasts.filter(x => server.trackedNotifications.values.includes(x))
    property var times: ({})       // id -> Date it arrived
    property int tick: 0           // +1 every 30 s: "5m" ages refresh
    Timer { interval: 30000; running: true; repeat: true; onTriggered: n.tick++ }
    // app names (as in the notification header) that never get the sound - e.g. ones that ring on their own
    readonly property var quietApps: []
    // sounds/ (made with ffmpeg, commands in README): normal = the freedesktop theme's message-new-instant
    // ("ding" + reverb) +6 dB; critical = two quick 2 kHz beeps, as loud as a file goes
    function soundFile(name) { return Qt.resolvedUrl("sounds/" + name + ".oga").toString().replace(/^file:\/\//, ""); }
    readonly property string sound: soundFile("normal")
    readonly property string criticalSound: soundFile("critical")

    NotificationServer {
        id: server
        keepOnReload: true
        persistenceSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: false
        bodyImagesSupported: false
        actionsSupported: true
        actionIconsSupported: false
        imageSupported: true
        inlineReplySupported: false
        extraHints: ["suppress-sound"]
        onNotification: notif => {
            notif.tracked = true;
            const t = Object.assign({}, n.times);
            t[notif.id] = new Date();
            n.times = t;
            if (!n.quiet || notif.urgency === NotificationUrgency.Critical) {
                n.toasts = [notif].concat(n.toasts.filter(x => x !== notif)).slice(0, 5);
                n.ring(notif);
            } else if (notif.transient)
                notif.dismiss();
        }
    }

    function ring(notif) {
        const h = notif.hints || {};
        if (h["suppress-sound"] || quietApps.includes(notif.appName)) return;
        // one sound for every app (their sound-name / sound-file hints are ignored)
        const f = notif.urgency === NotificationUrgency.Critical ? criticalSound : sound;
        Quickshell.execDetached(["canberra-gtk-play", "-f", f, "-d", "notification"]);
    }
    function hideToast(notif) {
        toasts = toasts.filter(x => x !== notif);
        if (notif.transient) notif.dismiss();
    }
    function dismiss(notif) { toasts = toasts.filter(x => x !== notif); notif.dismiss(); }
    function clearAll() { for (const x of list) x.dismiss(); toasts = toasts.filter(x => x.transient); }
    // the default action (clicking the notification), else nothing
    function activate(notif) {
        const a = notif.actions.find(x => x.identifier === "default");
        if (a) { a.invoke(); return true; }
        return false;
    }
    function ago(notif) {
        const t = times[notif.id];
        if (!t) return "";
        const s = (Date.now() - t.getTime()) / 1000;
        return s < 60 ? "now" : s < 3600 ? Math.floor(s / 60) + "m" : s < 86400 ? Math.floor(s / 3600) + "h"
             : Qt.formatDateTime(t, "MM-dd");
    }

    function setDnd(on) { dnd = on; dndFile.setText(on ? "1" : "0"); }
    FileView {
        id: dndFile
        path: Quickshell.env("HOME") + "/.local/state/quickshell/dnd"
        printErrors: false
        onLoaded: n.dnd = text().trim() === "1"
    }

    // qs ipc call notifications toggleDnd / clear / count
    IpcHandler {
        target: "notifications"
        function toggleDnd(): void { n.setDnd(!n.dnd); }
        function clear(): void { n.clearAll(); }
        function count(): int { return n.count; }
    }
}
