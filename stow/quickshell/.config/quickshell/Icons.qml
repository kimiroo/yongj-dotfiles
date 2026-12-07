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
    // memory stick: board with three chips (holes), two contact strips split by the key notch
    readonly property var ram: ({ w: 640, h: 512, d:
        "M32 80h576a32 32 0 0 1 32 32v240H0V112a32 32 0 0 1 32-32z" +
        "M72 152h128v128H72z M256 152h128v128H256z M440 152h128v128H440z" +
        "M16 384h264v80H16z M360 384h264v80H360z" })
}
