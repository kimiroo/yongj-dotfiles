// Notification daemon (replaces swaync): owns org.freedesktop.Notifications while the shell runs.
// Every notification is kept (tracked) for the center (popups/Notifications.qml) until dismissed there;
// new ones also show as a toast (Toasts.qml) unless Do Not Disturb is on (critical ones always do).
// DND is kept across restarts in ~/.local/state/quickshell/dnd.
// Sound: each toast plays `sound` (critical: always `criticalSound`) through canberra-gtk-play, or the sound
// the app asked for (sound-name / sound-file hints). None when DND hides the
// toast, when the app says suppress-sound (it plays its own), or for apps in quietApps below.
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
    property var toasts: []        // notifications showing as a toast now (newest first)
    // the same, minus ones already closed (by the app, or dismissed in the center)
    readonly property var shownToasts: toasts.filter(x => server.trackedNotifications.values.includes(x))
    property var times: ({})       // id -> Date it arrived
    property int tick: 0           // +1 every 30 s: "5m" ages refresh
    Timer { interval: 30000; running: true; repeat: true; onTriggered: n.tick++ }
    // app names (as in the notification header) that never get the sound - e.g. ones that ring on their own
    readonly property var quietApps: []
    // normal: a freedesktop theme sound name. Critical: sounds/critical.oga = two short 1 kHz beeps (made with
    // ffmpeg, see README; the theme's dialog-warning was too quiet to notice)
    readonly property string sound: "message-new-instant"
    readonly property string criticalSound: Qt.resolvedUrl("sounds/critical.oga").toString().replace(/^file:\/\//, "")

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
        extraHints: ["suppress-sound", "sound-name", "sound-file"]
        onNotification: notif => {
            notif.tracked = true;
            const t = Object.assign({}, n.times);
            t[notif.id] = new Date();
            n.times = t;
            if (!n.dnd || notif.urgency === NotificationUrgency.Critical) {
                n.toasts = [notif].concat(n.toasts.filter(x => x !== notif)).slice(0, 5);
                n.ring(notif);
            } else if (notif.transient)
                notif.dismiss();
        }
    }

    function ring(notif) {
        const h = notif.hints || {};
        if (h["suppress-sound"] || quietApps.includes(notif.appName)) return;
        const file = String(h["sound-file"] || ""), name = String(h["sound-name"] || "");
        const how = notif.urgency === NotificationUrgency.Critical ? ["-f", criticalSound]
                  : file !== "" ? ["-f", file] : ["-i", name || sound];
        Quickshell.execDetached(["canberra-gtk-play"].concat(how, ["-d", "notification"]));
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

    function setDnd(on) { dnd = on; dndFile.setText(on ? "1" : "0"); if (on) for (const x of toasts) if (x.urgency !== NotificationUrgency.Critical) hideToast(x); }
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
