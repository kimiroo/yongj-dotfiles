// Battery text and icon, shared by the bar item and the battery popup (popups/Battery.qml).
pragma Singleton
import Quickshell
import Quickshell.Services.UPower
import QtQuick

Singleton {
    // 4637 s -> "1h 17m", 300 -> "5m"
    function dur(s) {
        const m = Math.round(s / 60);
        return m >= 60 ? Math.floor(m / 60) + "h " + (m % 60) + "m" : m + "m";
    }
    function pct(d) { return Math.round(d.percentage * 100); }
    function charging(d) { return d.state === UPowerDeviceState.Charging || d.state === UPowerDeviceState.PendingCharge; }
    // on AC: charging, full, or held below full by a charge limit
    function plugged(d) { return !UPower.onBattery; }
    // Font Awesome battery by level (empty / quarter / half / three-quarters / full); plug while on AC
    function glyph(d) {
        if (plugged(d)) return "";
        const v = pct(d);
        return v >= 88 ? "" : v >= 63 ? "" : v >= 38 ? "" : v >= 13 ? "" : "";
    }
    function stateText(d) {
        switch (d.state) {
        case UPowerDeviceState.Charging: return "Charging";
        case UPowerDeviceState.Discharging: return "On battery";
        case UPowerDeviceState.FullyCharged: return "Fully charged";
        case UPowerDeviceState.PendingCharge: return "Plugged in, not charging";
        case UPowerDeviceState.Empty: return "Empty";
        default: return plugged(d) ? "Plugged in" : "On battery";
        }
    }
    // "41% · On battery\n1h 17m left · 20.1 W" (+ health when long)
    function summary(d, long) {
        const lines = [pct(d) + "% · " + stateText(d)];
        const t = d.state === UPowerDeviceState.Charging && d.timeToFull > 0 ? dur(d.timeToFull) + " to full"
                : d.state === UPowerDeviceState.Discharging && d.timeToEmpty > 0 ? dur(d.timeToEmpty) + " left" : "";
        const w = d.changeRate > 0.05 ? d.changeRate.toFixed(1) + " W" : "";
        if (t || w) lines.push([t, w].filter(x => x).join(" · "));
        if (long && d.healthSupported && d.healthPercentage > 0) lines.push("Health " + Math.round(d.healthPercentage) + "%");
        return lines.join("\n");
    }
}
