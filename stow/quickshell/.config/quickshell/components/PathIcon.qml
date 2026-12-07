// A drawn icon (Icons.qml) in one color, like a font glyph: `size` = its height in px, the width follows
// the icon's own box. Fill icons use the even-odd rule (holes = inner shapes); stroke icons are lines;
// `cut` = lines drawn on top in cutColor.
import QtQuick
import QtQuick.Shapes

Item {
    id: ic
    property var icon: null        // an entry of Icons.qml: { w, h, d, stroke? }
    property real size: 14
    property color color: "white"
    property color cutColor: "black"   // the background, for icons with a `cut`
    readonly property real k: icon ? size / icon.h : 1
    implicitWidth: icon ? Math.round(icon.w * k) : 0
    implicitHeight: size
    Shape {
        width: ic.icon ? ic.icon.w : 0
        height: ic.icon ? ic.icon.h : 0
        scale: ic.k
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer   // smooth edges at small sizes
        ShapePath {
            fillRule: ShapePath.OddEvenFill
            fillColor: ic.icon?.stroke ? "transparent" : ic.color
            strokeColor: ic.icon?.stroke ? ic.color : "transparent"
            strokeWidth: ic.icon?.stroke ?? 0
            joinStyle: ShapePath.MiterJoin
            capStyle: ShapePath.SquareCap
            PathSvg { path: ic.icon?.d ?? "" }
        }
        // `cut`: lines drawn over it in cutColor (the background) - a carved-out symbol of a set line width
        ShapePath {
            fillColor: "transparent"
            strokeColor: ic.icon?.cut ? ic.cutColor : "transparent"
            strokeWidth: ic.icon?.cutWidth ?? 0
            joinStyle: ShapePath.MiterJoin
            capStyle: ShapePath.FlatCap
            PathSvg { path: ic.icon?.cut ?? "" }
        }
    }
}
