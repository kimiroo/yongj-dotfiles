// The desktop wallpaper (~/.local/share/wallpaper/current.png, set by stow/wallpaper's `wallpaper set`).
// `rev` changes when the picture changes (`qs ipc call wallpaper changed`, called by that script), so
// Images showing it reload (the path stays the same, so Qt's cache would keep the old picture otherwise).
pragma Singleton
import Quickshell
import QtQuick

Singleton {
    readonly property string path: Quickshell.env("HOME") + "/.local/share/wallpaper/current.png"
    property int rev: 0
    readonly property string url: "file://" + path + "?" + rev
    function changed() { rev++; }
}
