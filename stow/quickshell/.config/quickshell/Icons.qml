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
    // memory stick: board with three chips (holes), two contact strips split by the key notch.
    // Narrower than the GPU icon (576 wide, at glyphSize 14 about 16 px), so it looks no bigger than CPU / GPU
    readonly property var ram: ({ w: 576, h: 512, d:
        "M40 112h496a24 24 0 0 1 24 24v184H16V136a24 24 0 0 1 24-24z" +
        "M64 168h112v96H64z M232 168h112v96H232z M400 168h112v96H400z" +
        "M24 352h232v72H24z M320 352h232v72H320z" })
    // wired network: an Ethernet (RJ45) socket - frame, the port opening with its latch slot, three contacts
    readonly property var ethernet: ({ w: 512, h: 512, d:
        "M72 32h368a40 40 0 0 1 40 40v368a40 40 0 0 1-40 40H72a40 40 0 0 1-40-40V72a40 40 0 0 1 40-40z" +
        "M112 128h288v208h-72v64H184v-64h-72z" +
        "M156 128h48v88h-48z M232 128h48v88h-48z M308 128h48v88h-48z" })
}
