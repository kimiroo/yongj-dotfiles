// Notification toasts (replaces swaync's popups): top right of the focused monitor (Mango's "active"),
// under the bar. Newest on top, at most 5. Each stays 6 s (critical: until closed; the app's own timeout
// if it set one); the pointer over a toast holds it. Click = default action; x = dismiss; either way it goes.
// Closing a toast by timeout keeps the notification in the center (bar bell, Super+Shift+N).
// A new toast is laid out unseen first (text wrapped, picture loaded; ~0.1 s) and then shown at its full
// height - it used to appear short and then grow.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs
import qs.components

PanelWindow {
    id: w
    screen: Quickshell.screens.find(s => Mango.mon(s.name)?.active) ?? Quickshell.screens[0]
    visible: Notifs.shownToasts.length > 0
    anchors { top: true; right: true }
    margins { top: 8; right: 8 }
    implicitWidth: 380
    implicitHeight: col.implicitHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "notifications"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    ColumnLayout {
        id: col
        width: parent.width
        spacing: 8
        Repeater {
            model: Notifs.shownToasts
            NotifCard {
                id: card
                required property var modelData
                notif: modelData
                toast: true
                Layout.fillWidth: true
                property bool shown: false
                opacity: shown ? 1 : 0
                Timer { running: !card.shown; interval: 100; repeat: true; onTriggered: if (card.settled || ++tries > 6) card.shown = true; property int tries: 0 }
                readonly property int life: notif.urgency === NotificationUrgency.Critical ? 0
                    : notif.expireTimeout > 0 ? Math.max(2000, notif.expireTimeout * (notif.expireTimeout < 1000 ? 1000 : 1)) : 6000
                Timer {
                    interval: card.life
                    running: card.shown && card.life > 0 && !hold.hovered
                    onTriggered: Notifs.hideToast(card.notif)
                }
                HoverHandler { id: hold }
                onActivated: Notifs.dismiss(notif)
                onCloseClicked: Notifs.dismiss(notif)
            }
        }
    }
}
