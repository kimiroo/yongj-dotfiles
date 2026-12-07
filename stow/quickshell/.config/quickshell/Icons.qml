// Icons drawn for the bar where the icon fonts have nothing good at bar size (components/PathIcon.qml):
// SVG path data in a w x h box; fill icons use even-odd (inner shapes are holes), `stroke` = line width.
pragma Singleton
import Quickshell

Singleton {
    // graphics card: bracket, board with two fans, PCIe tab (Font Awesome has none; the Nerd Font one is tiny)
    readonly property var gpu: ({ w: 640, h: 512, d:
        "M0 64a32 32 0 0 1 32-32h16v448H32a32 32 0 0 1-32-32z" +
        "M96 96h496a48 48 0 0 1 48 48v208a48 48 0 0 1-48 48H96z" +
        "M248 152a96 96 0 1 0 0.1 0z M464 152a96 96 0 1 0 0.1 0z" +
        "M248 212a36 36 0 1 0 0.1 0z M464 212a36 36 0 1 0 0.1 0z" +
        "M160 400h288v40a24 24 0 0 1-24 24H184a24 24 0 0 1-24-24z" })
    // One style for all of them (like Font Awesome solid): outer corners r 48, holes and small parts r 16,
    // sizes on the same 512-high grid; the bar draws them at glyphSize 14.
    // memory stick: board with three chips (holes), two contact strips split by the key notch
    readonly property var ram: ({ w: 576, h: 512, d:
        rr(16, 64, 544, 272, 48) +
        rr(64, 120, 112, 160, 16) + rr(232, 120, 112, 160, 16) + rr(400, 120, 112, 160, 16) +
        rr(32, 368, 216, 72, 16, true) + rr(328, 368, 216, 72, 16, true) })
    // wired network: an Ethernet (RJ45) socket - frame, the port opening with a small latch slot, three contacts
    readonly property var ethernet: ({ w: 512, h: 512, d:
        rr(32, 32, 448, 448, 48) +
        "M96 96h320v248h-72v48H168v-48H96z" +
        "M152 96h48v80h-48z M232 96h48v80h-48z M312 96h48v80h-48z" })
    // Bluetooth: rounded badge with the rune carved out (cut, in the bar color)
    readonly property var bluetooth: ({ w: 448, h: 512, d: rr(16, 0, 416, 512, 192),
        cut: "M116 168L328 344L224 432V80L328 168L116 344", cutWidth: 34 })

    // rounded rectangle path (bottomOnly: square top corners, for parts that hang below)
    function rr(x, y, w, h, r, bottomOnly) {
        const t = bottomOnly ? 0 : r;
        return `M${x + t} ${y}h${w - 2 * t}` + (t ? `a${t} ${t} 0 0 1 ${t} ${t}` : "") +
               `v${h - t - r}a${r} ${r} 0 0 1 ${-r} ${r}h${-(w - 2 * r)}a${r} ${r} 0 0 1 ${-r} ${-r}` +
               `v${-(h - t - r)}` + (t ? `a${t} ${t} 0 0 1 ${t} ${-t}` : "") + "z";
    }
}
