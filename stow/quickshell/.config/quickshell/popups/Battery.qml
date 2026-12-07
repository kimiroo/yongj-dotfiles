// Battery (bar battery, laptops only): level, state, time left / to full, power draw, health; power profile
// (Power saver / Balanced / Performance, the current one = stripe). UPower + power-profiles API (tuned-ppd on Fedora).
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import qs
import qs.components

ColumnLayout {
    id: p
    property string arg: ""
    property string corner: "cursor"
    signal done()
    spacing: 0
    property int panelWidth: 280

    readonly property var bat: UPower.displayDevice
    readonly property var profiles: [
        { p: PowerProfile.PowerSaver, name: "Power saver", glyph: "" },     // leaf
        { p: PowerProfile.Balanced, name: "Balanced", glyph: "" },         // scale
        { p: PowerProfile.Performance, name: "Performance", glyph: "" }    // gauge
    ].filter(x => x.p !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)

    Heading { title: true; text: "Battery" }
    Note { visible: !p.bat.isLaptopBattery; text: "No battery" }
    Text {
        visible: p.bat.isLaptopBattery
        Layout.leftMargin: Theme.padL; Layout.rightMargin: Theme.padR; Layout.bottomMargin: 6
        Layout.fillWidth: true
        text: BatteryInfo.summary(p.bat, true)
        lineHeight: 1.2
        font.family: Theme.font; font.pixelSize: Theme.size; color: Theme.muted
    }
    Heading { text: "Power profile" }
    Repeater {
        model: p.profiles
        MenuRow {
            required property var modelData
            text: modelData.name; glyph: modelData.glyph
            current: PowerProfiles.profile === modelData.p
            onClicked: { PowerProfiles.profile = modelData.p; p.done(); }
        }
    }
    // the daemon lowered Performance by itself (hot laptop, lap detected)
    Note {
        visible: PowerProfiles.profile === PowerProfile.Performance
                 && PowerProfiles.degradationReason !== PerformanceDegradationReason.None
        text: "Performance limited: " + PerformanceDegradationReason.toString(PowerProfiles.degradationReason)
    }
    Item { implicitHeight: 4 }
}
