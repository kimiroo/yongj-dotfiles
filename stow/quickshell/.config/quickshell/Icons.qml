// Bar icons on the pixel grid (components/PathIcon.qml): SVG path data where 1 unit = 1 screen pixel, every
// edge on a whole pixel, so they are sharp at 1x (and at 2x, 3x). The old ones were drawn on a 640x512 grid
// and scaled to 14 px - edges fell between pixels and smudged. `d` = solid pixels, `soft` = half-transparent
// pixels (smoothed corners). The pixel art above each is the source ('#' solid, '+' soft): change the art,
// then the paths (one rectangle per run of pixels; merged down rows).
pragma Singleton
import Quickshell

Singleton {
    // graphics card: bracket, board with two fans (hub in the middle), PCIe tab
    //   #.................
    //   #.+##############+
    //   #.################
    //   #.###....###....##
    //   #.##......#......#
    //   #.##..##..#..##..#
    //   #.##..##..#..##..#
    //   #.##......#......#
    //   #.###....###....##
    //   #.################
    //   #.+##############+
    //   #....#########....
    //   #....+#######+....
    //   #.................
    readonly property var gpu: ({ w: 18, h: 14,
        d: "M0 0h1v14h-1zM3 1h14v1h-14zM2 2h16v1h-16zM2 3h3v1h-3zM9 3h3v1h-3zM16 3h2v1h-2zM2 4h2v4h-2zM10 4h1v4h-1zM17 4h1v4h-1zM6 5h2v2h-2zM13 5h2v2h-2zM2 8h3v1h-3zM9 8h3v1h-3zM16 8h2v1h-2zM2 9h16v1h-16zM3 10h14v1h-14zM5 11h9v1h-9zM6 12h7v1h-7z",
        soft: "M2 1h1v1h-1zM17 1h1v1h-1zM2 10h1v1h-1zM17 10h1v1h-1zM5 12h1v1h-1zM13 12h1v1h-1z" })
    // memory stick: board with three chips, a row of contact pins across the whole width (like a real stick), split by the key notch
    //   .................
    //   .................
    //   +###############+
    //   #################
    //   ##...##...##...##
    //   ##...##...##...##
    //   ##...##...##...##
    //   ##...##...##...##
    //   #################
    //   #################
    //   #.#.#.#...#.#.#.#
    //   #.#.#.#...#.#.#.#
    //   .................
    //   .................
    readonly property var ram: ({ w: 17, h: 14,
        d: "M1 2h15v1h-15zM0 3h17v1h-17zM0 4h2v4h-2zM5 4h2v4h-2zM10 4h2v4h-2zM15 4h2v4h-2zM0 8h17v2h-17zM0 10h1v2h-1zM2 10h1v2h-1zM4 10h1v2h-1zM6 10h1v2h-1zM10 10h1v2h-1zM12 10h1v2h-1zM14 10h1v2h-1zM16 10h1v2h-1z",
        soft: "M0 2h1v1h-1zM16 2h1v1h-1z" })
    // wired network: Ethernet (RJ45) socket - frame, opening with the latch slot below, four contacts
    //   +############+
    //   ##############
    //   ##..........##
    //   ##.#.#.#.#..##
    //   ##.#.#.#.#..##
    //   ##..........##
    //   ##..........##
    //   ##..........##
    //   ##..........##
    //   ###........###
    //   #####....#####
    //   #####....#####
    //   ##############
    //   +############+
    readonly property var ethernet: ({ w: 14, h: 14,
        d: "M1 0h12v1h-12zM0 1h14v1h-14zM0 2h2v7h-2zM12 2h2v7h-2zM3 3h1v2h-1zM5 3h1v2h-1zM7 3h1v2h-1zM9 3h1v2h-1zM0 9h3v1h-3zM11 9h3v1h-3zM0 10h5v2h-5zM9 10h5v2h-5zM0 12h14v1h-14zM1 13h12v1h-12z",
        soft: "M0 0h1v1h-1zM13 0h1v1h-1zM0 13h1v1h-1zM13 13h1v1h-1z" })
    // Bluetooth: rounded badge with the rune cut out (1 px lines)
    //   ..+#####+..
    //   .#########.
    //   +####.####+
    //   #####..####
    //   ##.##.#.###
    //   ###.#.##.##
    //   ####..#.###
    //   #####..####
    //   #####..####
    //   ####..#.###
    //   ###.#.##.##
    //   ##.##.#.###
    //   #####..####
    //   +####.####+
    //   .#########.
    //   ..+#####+..
    readonly property var bluetooth: ({ w: 11, h: 16,
        d: "M3 0h5v1h-5zM1 1h9v1h-9zM1 2h4v1h-4zM6 2h4v1h-4zM0 3h5v1h-5zM7 3h4v1h-4zM0 4h2v1h-2zM3 4h2v1h-2zM6 4h1v1h-1zM8 4h3v1h-3zM0 5h3v1h-3zM4 5h1v1h-1zM6 5h2v1h-2zM9 5h2v1h-2zM0 6h4v1h-4zM6 6h1v1h-1zM8 6h3v1h-3zM0 7h5v2h-5zM7 7h4v2h-4zM0 9h4v1h-4zM6 9h1v1h-1zM8 9h3v1h-3zM0 10h3v1h-3zM4 10h1v1h-1zM6 10h2v1h-2zM9 10h2v1h-2zM0 11h2v1h-2zM3 11h2v1h-2zM6 11h1v1h-1zM8 11h3v1h-3zM0 12h5v1h-5zM7 12h4v1h-4zM1 13h4v1h-4zM6 13h4v1h-4zM1 14h9v1h-9zM3 15h5v1h-5z",
        soft: "M2 0h1v1h-1zM8 0h1v1h-1zM0 2h1v1h-1zM10 2h1v1h-1zM0 13h1v1h-1zM10 13h1v1h-1zM2 15h1v1h-1zM8 15h1v1h-1z" })
}
