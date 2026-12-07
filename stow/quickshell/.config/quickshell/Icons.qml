// Bar icons on the pixel grid (components/PathIcon.qml): SVG path data where 1 unit = 1 screen pixel, every
// edge on a whole pixel, so they are sharp at 1x (and at 2x, 3x). The old ones were drawn on a 640x512 grid
// and scaled to 14 px - edges fell between pixels and smudged. `d` = solid pixels, `soft` = half-transparent
// pixels (smoothed corners), `edge` = a faint 1 px rim around the outside (like the soft edge of a font glyph,
// so they sit next to the Font Awesome icons; not inside holes or 1 px slits). The pixel art above each is the
// source ('#' solid, '+' soft): change the art, then the paths (one rectangle per run of pixels; merged down
// rows; `edge` = outside pixels touching '#').
pragma Singleton
import Quickshell

Singleton {
    // graphics card: bracket, board with two fans (hub in the middle), PCIe pins (comb, like the RAM's)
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
    //   #....#.#.#.#.#....
    //   #....#.#.#.#.#....
    //   #.................
    readonly property var gpu: ({ w: 18, h: 14,
        d: "M0 0h1v14h-1zM3 1h14v1h-14zM2 2h16v1h-16zM2 3h3v1h-3zM9 3h3v1h-3zM16 3h2v1h-2zM2 4h2v4h-2zM10 4h1v4h-1zM17 4h1v4h-1zM6 5h2v2h-2zM13 5h2v2h-2zM2 8h3v1h-3zM9 8h3v1h-3zM16 8h2v1h-2zM2 9h16v1h-16zM3 10h14v1h-14zM5 11h1v2h-1zM7 11h1v2h-1zM9 11h1v2h-1zM11 11h1v2h-1zM13 11h1v2h-1z",
        soft: "M2 1h1v1h-1zM17 1h1v1h-1zM2 10h1v1h-1zM17 10h1v1h-1z",
        edge: "M-1 0h1v1h-1zM-1 1h1v1h-1zM-1 2h1v1h-1zM-1 3h1v1h-1zM-1 4h1v1h-1zM-1 5h1v1h-1zM-1 6h1v1h-1zM-1 7h1v1h-1zM-1 8h1v1h-1zM-1 9h1v1h-1zM-1 10h1v1h-1zM-1 11h1v1h-1zM-1 12h1v1h-1zM-1 13h1v1h-1zM0 -1h1v1h-1zM0 14h1v1h-1zM1 0h1v1h-1zM1 1h1v1h-1zM1 10h1v1h-1zM1 11h1v1h-1zM1 12h1v1h-1zM1 13h1v1h-1zM3 0h1v1h-1zM3 11h1v1h-1zM4 0h1v1h-1zM4 11h1v1h-1zM4 12h1v1h-1zM5 0h1v1h-1zM5 13h1v1h-1zM6 0h1v1h-1zM7 0h1v1h-1zM7 13h1v1h-1zM8 0h1v1h-1zM9 0h1v1h-1zM9 13h1v1h-1zM10 0h1v1h-1zM11 0h1v1h-1zM11 13h1v1h-1zM12 0h1v1h-1zM13 0h1v1h-1zM13 13h1v1h-1zM14 0h1v1h-1zM14 11h1v1h-1zM14 12h1v1h-1zM15 0h1v1h-1zM15 11h1v1h-1zM16 0h1v1h-1zM16 11h1v1h-1zM18 2h1v1h-1zM18 3h1v1h-1zM18 4h1v1h-1zM18 5h1v1h-1zM18 6h1v1h-1zM18 7h1v1h-1zM18 8h1v1h-1zM18 9h1v1h-1z" })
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
        soft: "M0 2h1v1h-1zM16 2h1v1h-1z",
        edge: "M-1 3h1v1h-1zM-1 4h1v1h-1zM-1 5h1v1h-1zM-1 6h1v1h-1zM-1 7h1v1h-1zM-1 8h1v1h-1zM-1 9h1v1h-1zM-1 10h1v1h-1zM-1 11h1v1h-1zM0 12h1v1h-1zM1 1h1v1h-1zM2 1h1v1h-1zM2 12h1v1h-1zM3 1h1v1h-1zM4 1h1v1h-1zM4 12h1v1h-1zM5 1h1v1h-1zM6 1h1v1h-1zM6 12h1v1h-1zM7 1h1v1h-1zM7 10h1v1h-1zM7 11h1v1h-1zM8 1h1v1h-1zM8 10h1v1h-1zM9 1h1v1h-1zM9 10h1v1h-1zM9 11h1v1h-1zM10 1h1v1h-1zM10 12h1v1h-1zM11 1h1v1h-1zM12 1h1v1h-1zM12 12h1v1h-1zM13 1h1v1h-1zM14 1h1v1h-1zM14 12h1v1h-1zM15 1h1v1h-1zM16 12h1v1h-1zM17 3h1v1h-1zM17 4h1v1h-1zM17 5h1v1h-1zM17 6h1v1h-1zM17 7h1v1h-1zM17 8h1v1h-1zM17 9h1v1h-1zM17 10h1v1h-1zM17 11h1v1h-1z" })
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
        soft: "M0 0h1v1h-1zM13 0h1v1h-1zM0 13h1v1h-1zM13 13h1v1h-1z",
        edge: "M-1 1h1v1h-1zM-1 2h1v1h-1zM-1 3h1v1h-1zM-1 4h1v1h-1zM-1 5h1v1h-1zM-1 6h1v1h-1zM-1 7h1v1h-1zM-1 8h1v1h-1zM-1 9h1v1h-1zM-1 10h1v1h-1zM-1 11h1v1h-1zM-1 12h1v1h-1zM1 -1h1v1h-1zM1 14h1v1h-1zM2 -1h1v1h-1zM2 14h1v1h-1zM3 -1h1v1h-1zM3 14h1v1h-1zM4 -1h1v1h-1zM4 14h1v1h-1zM5 -1h1v1h-1zM5 14h1v1h-1zM6 -1h1v1h-1zM6 14h1v1h-1zM7 -1h1v1h-1zM7 14h1v1h-1zM8 -1h1v1h-1zM8 14h1v1h-1zM9 -1h1v1h-1zM9 14h1v1h-1zM10 -1h1v1h-1zM10 14h1v1h-1zM11 -1h1v1h-1zM11 14h1v1h-1zM12 -1h1v1h-1zM12 14h1v1h-1zM14 1h1v1h-1zM14 2h1v1h-1zM14 3h1v1h-1zM14 4h1v1h-1zM14 5h1v1h-1zM14 6h1v1h-1zM14 7h1v1h-1zM14 8h1v1h-1zM14 9h1v1h-1zM14 10h1v1h-1zM14 11h1v1h-1zM14 12h1v1h-1z" })
}
