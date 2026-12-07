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
    // About the GPU icon's proportions (608 wide), drawn a bit smaller (glyphSize 13)
    readonly property var ram: ({ w: 608, h: 512, d:
        "M40 72h528a24 24 0 0 1 24 24v232H16V96a24 24 0 0 1 24-24z" +
        "M64 128h120v144H64z M244 128h120v144H244z M424 128h120v144H424z" +
        "M24 360h248v72H24z M336 360h248v72H336z" })
    // wired network: an Ethernet (RJ45) socket - frame, the port opening with its latch slot, three contacts
    readonly property var ethernet: ({ w: 512, h: 512, d:
        "M72 32h368a40 40 0 0 1 40 40v368a40 40 0 0 1-40 40H72a40 40 0 0 1-40-40V72a40 40 0 0 1 40-40z" +
        "M88 88h336v224h-72v112H160V312H88z" +
        "M144 88h48v80h-48z M232 88h48v80h-48z M320 88h48v80h-48z" })
}
