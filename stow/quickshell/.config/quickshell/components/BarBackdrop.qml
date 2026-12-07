// The bar's frosted background, drawn here instead of by Mango (layer_rule no_blur for the "bar" layer).
// Why: behind the bar there is only ever the wallpaper (windows stay below it), and Mango's live blur
// (blur_optimized=0) darkens a 30 px strip at the screen edge and flickers there whenever another part of
// the screen redraws (cursor blink, focus change). Here: the wallpaper, placed like swaybg's `fill`
// (centered, cropped), blurred at 1/4 size (cheap, and the screen edge repeats instead of fading to black),
// then toned like Mango's blur (brightness 0.7, contrast 0.8 in stow/mango: x -> 0.56 x + 0.1) and covered
// with Theme.barBg like before.
import QtQuick
import QtQuick.Effects
import qs

Item {
    id: r
    required property var screen         // the bar's screen: the wallpaper is laid out for its full size
    readonly property int k: 4            // work at 1/k size
    clip: true

    Item {
        // the whole screen at 1/k size, scaled back up; only its top strip is visible
        width: Math.ceil(r.screen.width / r.k); height: Math.ceil(r.screen.height / r.k)
        transformOrigin: Item.TopLeft
        scale: r.k
        Image {
            id: wall
            anchors.fill: parent
            visible: false
            source: Wallpaper.url
            sourceSize: Qt.size(parent.width, parent.height)
            fillMode: Image.PreserveAspectCrop
            cache: false
            asynchronous: true
        }
        MultiEffect {
            anchors.fill: parent
            source: wall
            autoPaddingEnabled: false       // no transparent margin: edges repeat, no dark rim
            blurEnabled: true
            blurMax: 32
            blur: 1.0
            saturation: 0.1
        }
    }
    // Mango's tone: 0.56 x + 0.1 = mixing in gray 0.227 at 44 %
    Rectangle { anchors.fill: parent; color: Qt.rgba(0.227, 0.227, 0.227, 0.44) }
    Rectangle { anchors.fill: parent; color: Theme.barBg }
}
