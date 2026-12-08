// The top bar, one per monitor (replaces Waybar; same layout and look):
//   left:   /<user> (app menu) | tags | layout | now playing
//   center: focused window title (of this monitor)
//   right:  tray | caffeine, GTK light/dark, displays, bluetooth | cpu | gpu | memory | network | volume | battery (laptops) | clock | notifications | power
// Clicks open the popups (signal openPopup -> shell.qml). Data: Mango.qml, BarData.qml, Quickshell services.
// Tooltips: hover a segment (or tray icon) for 0.5 s -> a small box under it (`tip`); gone on leave or click.
// They show state only; the mouse actions (right-click, wheel) are listed in README.md, not in the tooltips.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Bluetooth
import qs
import qs.components as C

PanelWindow {
    id: bar
    signal openPopup(string name, string arg)
    readonly property var mon: Mango.mon(screen?.name ?? "")
    readonly property var st: BarData.stats

    anchors { top: true; left: true; right: true }
    implicitHeight: 30
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "bar"

    C.BarBackdrop { anchors.fill: parent; screen: bar.screen }

    // ---------- tooltip: one per bar, for the hovered item (any Item with a `tip` string) ----------
    property Item tipItem: null
    property bool tipShown: false
    readonly property string tipText: tipItem?.tip ?? ""     // live: follows the item's tip while shown
    function tipHover(item, on) {
        if (on) { tipItem = item; tipShown = false; tipTimer.restart(); }
        else if (tipItem === item) { tipTimer.stop(); tipShown = false; }
    }
    function tipHide() { tipTimer.stop(); tipShown = false; }
    Timer { id: tipTimer; interval: 500; onTriggered: bar.tipShown = true }
    PopupWindow {
        visible: bar.tipShown && bar.tipText !== "" && bar.tipItem !== null
        anchor.item: bar.tipItem
        anchor.rect.x: (bar.tipItem?.width ?? 0) / 2
        anchor.rect.y: bar.tipItem?.height ?? 0
        anchor.edges: Edges.Top
        anchor.gravity: Edges.Bottom
        anchor.margins.top: 4
        implicitWidth: tipBox.width
        implicitHeight: tipBox.height
        color: "transparent"
        Rectangle {
            id: tipBox
            width: Math.ceil(tipLabel.implicitWidth) + 20
            height: Math.ceil(tipLabel.implicitHeight) + 12
            color: Theme.surface      // not see-through: nothing blurs behind a tooltip
            border.color: Theme.border; border.width: 1
            Text {
                id: tipLabel
                anchors.centerIn: parent
                text: bar.tipText
                font.family: Theme.font; font.pixelSize: 13
                color: Theme.fg
                lineHeight: 1.15
            }
        }
    }
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.border }

    // one clickable bar segment: [glyph][label], padded, optional hover background
    component Seg: Item {
        id: seg
        property string glyph: ""
        property string glyphFamily: Theme.icons
        property int glyphSize: 14
        property var glyphIcon: null      // an Icons.qml icon (pixel grid, its own size) instead of a font glyph
        property string label: ""
        property bool mono: false
        property color tint: Theme.fg
        property int padL: 7
        property int padR: 7
        property int gap: 0
        property bool hoverBg: false
        property string tip: ""           // tooltip text (several lines ok); "" = none
        signal clicked()
        signal hovered(bool on)
        signal rightClicked()
        signal middleClicked()
        signal wheel(int delta)
        // whole pixels, so every segment (and its pixel icon) starts on a pixel boundary
        implicitWidth: Math.ceil(row.implicitWidth) + padL + padR
        Layout.fillHeight: true
        Rectangle { anchors.fill: parent; anchors.bottomMargin: 1; color: Theme.surface2; visible: seg.hoverBg && ma.containsMouse }
        Row {
            id: row
            x: seg.padL
            y: Math.round((seg.height - height) / 2)
            spacing: seg.gap
            C.PathIcon {
                visible: seg.glyphIcon !== null
                y: Math.round((row.height - height) / 2)
                icon: seg.glyphIcon
                color: seg.tint
            }
            Text {
                visible: seg.glyph !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: seg.glyph
                font.family: seg.glyphFamily; font.weight: 900; font.pixelSize: seg.glyphSize
                color: seg.tint
            }
            Text {
                visible: seg.label !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: seg.label
                font.family: seg.mono ? Theme.mono : Theme.font; font.pixelSize: 14; font.weight: 600
                color: seg.tint
            }
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onContainsMouseChanged: { bar.tipHover(seg, containsMouse); seg.hovered(containsMouse); }
            onPressed: bar.tipHide()
            onClicked: e => e.button === Qt.RightButton ? seg.rightClicked()
                          : e.button === Qt.MiddleButton ? seg.middleClicked() : seg.clicked()
            onWheel: e => seg.wheel(e.angleDelta.y)
        }
    }
    component Sep: Text {
        text: "|"
        font.family: Theme.mono; font.pixelSize: 14
        color: Theme.border
        Layout.alignment: Qt.AlignVCenter
    }

    function pad(n, w) { return String(n).padStart(w, " "); }
    // bytes/s, compact like Waybar: 512B 6kB 1.2MB
    function rate(b) {
        const u = ["B", "kB", "MB", "GB"];
        let i = 0;
        while (b >= 1000 && i < u.length - 1) { b /= 1000; i++; }
        return (i >= 2 && b < 10 ? b.toFixed(1) : Math.round(b)) + u[i];
    }
    function cut(s, n) { return s.length > n ? s.slice(0, n - 1) + "…" : s; }

    // ---------- left ----------
    RowLayout {
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; bottomMargin: 1 }
        spacing: 0

        Seg {
            label: "/" + Quickshell.env("USER"); mono: true; tint: Theme.accent
            padL: 12; padR: 12; hoverBg: true
            onClicked: bar.openPopup("app-menu", "")
        }

        // tags 1-4 always; 5+ only when they have windows or are being viewed
        Item { implicitWidth: 4 }
        Repeater {
            model: (bar.mon?.tags ?? []).filter(t => t.index <= 4 || t.client_count > 0 || t.is_active)
            Item {
                id: tag
                required property var modelData
                Layout.fillHeight: true
                implicitWidth: tl.implicitWidth + 18
                Rectangle { anchors.fill: parent; color: Theme.surface2; visible: tma.containsMouse }
                Text {
                    id: tl
                    anchors.centerIn: parent
                    text: tag.modelData.index
                    font.family: Theme.font; font.pixelSize: 14; font.weight: 600
                    color: tag.modelData.is_urgent ? Theme.urgent
                         : tag.modelData.is_active || tma.containsMouse ? Theme.fg : Theme.muted
                }
                Rectangle {
                    anchors.bottom: parent.bottom; width: parent.width; height: 2
                    color: tag.modelData.is_urgent ? Theme.urgent : Theme.accent
                    visible: tag.modelData.is_active || tag.modelData.is_urgent
                }
                MouseArea {
                    id: tma
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: e => Mango.onMonitor(bar.screen.name,
                        e.button === Qt.RightButton ? "toggleview," + tag.modelData.index : "view," + tag.modelData.index + ",0")
                }
            }
        }

        Seg {
            readonly property var names: ({ T: "tile", S: "scroller", G: "grid", M: "monocle", K: "deck",
                CT: "center tile", RT: "right tile", VS: "v-scroller", VT: "v-tile", VG: "v-grid", VK: "v-deck",
                DW: "dwindle", F: "fair", VF: "v-fair" })
            visible: bar.mon !== null
            label: names[bar.mon?.layout_symbol] ?? (bar.mon?.layout_symbol ?? "")
            padL: 10; padR: 10; hoverBg: true
            onClicked: Mango.onMonitor(bar.screen.name, "switch_layout")
        }
        // Super+R adjust mode is on (arrows resize, Shift+arrows move; Esc leaves): say so, or keys seem broken
        Seg {
            visible: Mango.keymode !== "default"
            label: Mango.keymode.toUpperCase() + "  ·  arrows size · Shift move · Esc"
            tint: Theme.accent
            padL: 10; padR: 10; hoverBg: true
            onClicked: Quickshell.execDetached(["mmsg", "dispatch", "setkeymode,default"])
        }

        // now playing: any MPRIS player except the playerctld proxy; the playing one first
        Seg {
            readonly property var players: Mpris.players.values.filter(x => !x.dbusName.includes("playerctld"))
            readonly property var player: players.find(x => x.isPlaying) || players[0] || null
            visible: player !== null
            glyph: !player ? "" : player.isPlaying ? "" : player.playbackState === MprisPlaybackState.Paused ? "" : ""
            glyphSize: 12
            gap: 11
            label: player ? bar.cut([player.trackTitle, player.trackArtist].filter(s => s).join(" - "), 30) : ""
            padL: 10; padR: 10
            onClicked: bar.openPopup("media", "")
            onRightClicked: if (player?.canTogglePlaying) player.togglePlaying()
            onMiddleClicked: if (player?.canGoNext) player.next()
        }
    }

    // ---------- center: focused window of this monitor ----------
    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -0.5
        width: Math.min(implicitWidth, parent.width * 0.4)
        elide: Text.ElideRight
        text: bar.cut(bar.mon?.active_client?.title ?? "", 60)
        font.family: Theme.font; font.pixelSize: 14; font.weight: 600
        color: Theme.fg
    }

    // ---------- right ----------
    RowLayout {
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom; bottomMargin: 1 }
        spacing: 0

        // tray (StatusNotifierItem). Left = activate (menu if the app only has a menu), right = menu,
        // middle = secondary action, wheel = scroll
        Row {
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: 7; Layout.rightMargin: 13
            spacing: 8
            Repeater {
                // Fcitx is drawn as the 한/EN badge below instead (its keyboard icon is not in Qt's icon theme)
                model: SystemTray.items.values.filter(i => i.id !== "Fcitx")
                IconImage {
                    id: ti
                    required property var modelData
                    // the app's own tooltip (title + text), else its name
                    readonly property string tip: [modelData.tooltipTitle || modelData.title, modelData.tooltipDescription]
                        .filter(x => x).join("\n")
                    implicitSize: 20
                    source: modelData.icon
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        onContainsMouseChanged: bar.tipHover(ti, containsMouse)
                        onPressed: bar.tipHide()
                        onClicked: e => {
                            const it = ti.modelData;
                            if (e.button === Qt.MiddleButton) it.secondaryActivate();
                            // Wine/Proton icons (wine-sni-bridge) have no D-Bus menu: the right-click goes to
                            // the app, which opens its own menu
                            else if (e.button === Qt.RightButton && it.id.startsWith("wine-tray-"))
                                Quickshell.execDetached([BarData.home + "/.config/quickshell/scripts/tray", "context", it.id]);
                            else if (e.button === Qt.RightButton || it.onlyMenu) { if (it.hasMenu) bar.openPopup("tray-menu", it.id); }
                            else it.activate();
                        }
                        onWheel: e => ti.modelData.scroll(e.angleDelta.y, false)
                    }
                }
            }
        }

        // input method (fcitx5): 한 / EN, from Fcitx's tray item (its icon is "fcitx-hangul" while Korean is on).
        // Click = switch, like the Hangul key
        Seg {
            readonly property var fx: SystemTray.items.values.find(i => i.id === "Fcitx") ?? null
            readonly property bool ko: String(fx?.icon ?? "").includes("hangul")
            visible: fx !== null
            label: ko ? "한" : "EN"
            tip: ko ? "Korean input" : "English input"
            padL: 4; padR: 9
            onClicked: fx.activate()
        }
        Seg {
            readonly property var c: BarData.caffeine
            readonly property bool on: ["timer", "until", "indefinite"].includes(c?.class ?? "")
            glyph: ""; label: c?.text ?? ""
            tint: on ? Theme.accent : Theme.fg
            tip: "Caffeine: " + (c?.tooltip ?? "Off")
            onClicked: bar.openPopup("caffeine", "")
            onRightClicked: Quickshell.execDetached([BarData.home + "/.config/caffeine/caffeine", "right-click"])
        }
        Seg {
            glyph: BarData.dark ? "\uf186" : "\uf185"; glyphSize: 13   // moon / sun = GTK dark / light
            tip: BarData.dark ? "Dark theme" : "Light theme"
            onClicked: Quickshell.execDetached([BarData.home + "/.config/gtk-mode/gtk-mode", "toggle"])
        }
        // displays (like Twinkle Tray): brightness per monitor, turn off. Scroll = all monitors +-5
        Seg {
            glyph: "\ue163"; glyphSize: 13   // monitor
            // brightness per monitor, read (DDC/CI, ~0.4 s) when the mouse comes onto the button, inside the tooltip
            // delay - not polled: DDC/CI is slow and some monitors hiccup when asked too often
            id: dispSeg
            property var mons: []
            tip: mons.map(x => x.label + "  " + (!x.on ? "off" : x.brightness === null ? "-" : Math.round(100 * x.brightness / (x.max || 100)) + "%")).join("\n")
            onHovered: on => { if (on) dispRead.running = true; }
            Process {
                id: dispRead
                command: [BarData.home + "/.config/quickshell/scripts/display", "list"]
                stdout: StdioCollector { onStreamFinished: { try { dispSeg.mons = JSON.parse(text); } catch (e) {} } }
            }
            // Scroll: DDC/CI is slow (read + write ~0.5 s per monitor), so wheel notches are gathered for 150 ms
            // and written once: new value = the one already known (read on hover) + the gathered steps. The
            // tooltip shows it at once; `display set` drops queued older writes. Unknown values (still reading,
            // or not read yet): `display step` (reads first). 1.5 s after the last notch: read back the truth
            property int pending: 0
            Timer {
                id: dispFlush
                interval: 150
                onTriggered: {
                    if (dispRead.running) { restart(); return; }     // values on their way: use those
                    const d = dispSeg.pending; dispSeg.pending = 0;
                    if (!d) return;
                    const known = dispSeg.mons.filter(x => x.on && x.bus !== null && x.brightness !== null);
                    if (!known.length) {
                        Quickshell.execDetached([BarData.home + "/.config/quickshell/scripts/display", "step", (d > 0 ? "+" : "") + d]);
                    } else {
                        dispSeg.mons = dispSeg.mons.map(x => {
                            if (!known.includes(x)) return x;
                            const v = Math.max(0, Math.min(x.max || 100, x.brightness + d));
                            Quickshell.execDetached([BarData.home + "/.config/quickshell/scripts/display", "set", String(x.bus), String(v)]);
                            return Object.assign({}, x, { brightness: v });
                        });
                    }
                    dispReread.restart();
                }
            }
            Timer { id: dispReread; interval: 1500; onTriggered: if (!dispFlush.running && !dispSeg.pending) dispRead.running = true }
            onClicked: bar.openPopup("display", "")
            onWheel: d => { pending += d > 0 ? 5 : -5; dispFlush.restart(); dispReread.stop(); }
        }
        Seg {
            readonly property var adapter: Bluetooth.defaultAdapter
            readonly property var conn: adapter ? adapter.devices.values.filter(x => x.connected) : []
            visible: adapter !== null
            glyph: "\uf293"; glyphFamily: "Font Awesome 7 Brands"; glyphSize: 16; gap: 8   // Font Awesome (the drawn pixel badges looked worse)
            label: conn.length ? conn[0].name : ""
            tip: (!adapter?.enabled ? "Bluetooth off"
                  : conn.length ? conn.map(x => x.name + (x.batteryAvailable ? "  " + Math.round(x.battery * 100) + "%" : "")).join("\n")
                  : "Bluetooth on · nothing connected")
            tint: !adapter?.enabled ? Theme.muted : conn.length ? Theme.accent : Theme.fg
            onClicked: bar.openPopup("bluetooth", "")
            onRightClicked: adapter.enabled = !adapter.enabled
        }
        // network: icon only, with the other status icons (12-08: the live rate jumped every second; rates
        // are in the tooltip); right-click = show the IP/prefix next to it
        Seg {
            id: netSeg
            property bool showIp: false
            readonly property var n: bar.st?.net ?? null
            readonly property bool up: n && (n.kind === "ethernet" || n.kind === "wifi")
            // wired (and the IP view) = Ethernet socket (Icons.qml), Wi-Fi, or a broken link when down
            glyphIcon: up && (showIp || n.kind !== "wifi") ? Icons.ethernet : null
            glyph: glyphIcon ? "" : !n ? "" : n.kind === "wifi" ? "\uf1eb" : "\uf127"
            glyphSize: 14
            gap: 7
            label: up && showIp ? n.ip : ""
            mono: true
            tint: up ? Theme.fg : Theme.muted
            // link speed: Ethernet = negotiated (2.5 Gbit/s), Wi-Fi = current rate
            function speed(m) { return !m ? "" : m >= 1000 ? (m / 1000) + " Gbit/s" : m + " Mbit/s"; }
            tip: !up ? "Disconnected"
                 : (n.kind === "wifi" ? "Wi-Fi · " + n.ssid + "  " + n.signal + "%" : "Ethernet · " + n.dev)
                   + (n.speed ? "\nLink " + speed(n.speed) : "")
                   + "\n" + n.ip + "\n↓ " + bar.rate(n.rx) + "/s  ↑ " + bar.rate(n.tx) + "/s"
            onClicked: bar.openPopup("network", "")
            onRightClicked: showIp = !showIp
        }
        Sep {}
        Seg {
            glyph: ""; label: bar.st ? bar.pad(bar.st.cpu, 3) + "%" : ""; mono: true; padL: 10; padR: 6
            tip: bar.st ? "CPU " + bar.st.cpu + "%" : ""
            onClicked: bar.openPopup("sysinfo", "cpu")
        }
        Sep {}
        Seg {
            visible: bar.st?.gpu !== null
            glyphIcon: Icons.gpu   // Icons.qml
            label: bar.st ? bar.pad(bar.st.gpu ?? "", 3) + "%" : ""; mono: true; padL: 6; padR: 6
            tip: bar.st?.gpu != null ? "GPU " + bar.st.gpu + "%" : ""
            onClicked: bar.openPopup("sysinfo", "gpu")
        }
        Sep { visible: bar.st?.gpu !== null }
        Seg {
            glyphIcon: Icons.ram; label: bar.st ? bar.pad(bar.st.mem, 3) + "%" : ""; mono: true; padL: 6; padR: 6
            tip: bar.st ? "Memory " + bar.st.mem + "%" : ""
            onClicked: bar.openPopup("sysinfo", "mem")
        }
        Sep {}
        // volume: click = panel, right-click = mute, wheel = +-1%
        Seg {
            readonly property var sink: Pipewire.defaultAudioSink
            readonly property real vol: sink?.audio?.volume ?? 0
            readonly property bool muted: sink?.audio?.muted ?? false
            PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
            glyph: muted ? "" : vol < 0.34 ? "" : vol < 0.67 ? "" : ""
            label: muted ? " mute" : bar.pad(Math.round(vol * 100), 3) + "%"
            mono: true; padL: 6; padR: 10
            tint: muted ? Theme.urgent : Theme.fg
            tip: (sink?.description || sink?.nickname || sink?.name || "No output")
                 + "\nVolume: " + (muted ? "muted" : Math.round(vol * 100) + "%")
            onClicked: bar.openPopup("volume", "")
            onRightClicked: if (sink?.audio) sink.audio.muted = !sink.audio.muted
            onWheel: d => { if (sink?.audio) sink.audio.volume = Math.max(0, Math.min(1, Math.round(vol * 100 + (d > 0 ? 1 : -1)) / 100)); }
        }
        Sep { visible: batSeg.visible }
        // battery (laptops only; BatteryInfo.qml): level + %, plug while on AC; red at 15% or less on battery.
        // Click = battery / power profile popup, right-click = next power profile
        Seg {
            id: batSeg
            readonly property var d: UPower.displayDevice
            readonly property bool low: UPower.onBattery && d.percentage <= 0.15
            visible: d.isLaptopBattery
            glyph: BatteryInfo.glyph(d); glyphSize: 14; gap: 6
            label: BatteryInfo.pct(d) + "%"; mono: true
            tint: low ? Theme.urgent : BatteryInfo.charging(d) ? Theme.accent : Theme.fg
            tip: BatteryInfo.summary(d, false) + "\nPower profile: " + PowerProfile.toString(PowerProfiles.profile)
            onClicked: bar.openPopup("battery", "")
            onRightClicked: {
                const order = PowerProfiles.hasPerformanceProfile
                    ? [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance]
                    : [PowerProfile.PowerSaver, PowerProfile.Balanced];
                PowerProfiles.profile = order[(order.indexOf(PowerProfiles.profile) + 1) % order.length];
            }
        }
        Sep {}
        Seg {
            property bool date: false
            SystemClock { id: clock; precision: SystemClock.Minutes }
            label: Qt.formatDateTime(clock.date, date ? "yyyy-MM-dd" : "HH:mm"); mono: true
            // ISO date, English weekday (not the system locale)
            tip: clock.date.toLocaleString(Qt.locale("en_US"), "yyyy-MM-dd ddd HH:mm")
            onClicked: date = !date
        }
        Seg {
            // notifications (Notifs.qml): count; slashed bell = Do not disturb. Right-click = DND on/off
            glyph: Notifs.dnd ? "" : ""; gap: 5
            label: Notifs.count > 0 ? String(Notifs.count) : ""
            tint: Notifs.count > 0 ? Theme.accent : Theme.fg
            tip: (Notifs.count > 0 ? Notifs.count + (Notifs.count === 1 ? " new notification" : " new notifications") : "No new notifications")
                 + "\nDo not disturb: " + (Notifs.dnd ? "on" : Mango.fullscreen ? "on (fullscreen)" : "off")
            onClicked: bar.openPopup("notifications", "")
            onRightClicked: Notifs.setDnd(!Notifs.dnd)
        }
        Seg {
            glyph: ""; tint: Theme.accent; padL: 12; padR: 12; hoverBg: true
            tip: "Power"
            onClicked: bar.openPopup("power", "")
        }
    }
}
