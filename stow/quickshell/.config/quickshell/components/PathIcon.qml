// An icon from Icons.qml: SVG path data on a pixel grid (1 unit = 1 px), drawn at a whole-number `scale`
// (1 = as designed) in one color. `d` is drawn in `color`, `soft` at half opacity (smoothed corners),
// `edge` at `edgeOpacity` (soft outer rim).
// No antialiasing - every edge is on a pixel boundary; the parent must place it on whole pixels.
import QtQuick
import QtQuick.Shapes

Item {
    id: ic
    property var icon: null        // { w, h, d, soft, edge }
    property real edgeOpacity: 0.25
    property int scale: 1
    property color color: "white"
    implicitWidth: icon ? icon.w * scale : 0
    implicitHeight: icon ? icon.h * scale : 0
    Shape {
        width: ic.icon ? ic.icon.w : 0
        height: ic.icon ? ic.icon.h : 0
        transform: Scale { xScale: ic.scale; yScale: ic.scale }
        ShapePath {
            strokeColor: "transparent"
            fillColor: ic.color
            PathSvg { path: ic.icon?.d ?? "" }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: Qt.rgba(ic.color.r, ic.color.g, ic.color.b, ic.color.a * 0.5)
            PathSvg { path: ic.icon?.soft ?? "" }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: Qt.rgba(ic.color.r, ic.color.g, ic.color.b, ic.color.a * ic.edgeOpacity)
            PathSvg { path: ic.icon?.edge ?? "" }
        }
    }
}
