// Inline actions opened under a list row (right-click actions, a password entry): one fixed height with a
// little padding above and below, so every such strip looks the same whatever it holds (buttons only, or a
// text field). Children: Btn / Field with `Layout.fillHeight: true` (they take the strip's height).
// Right-align buttons with a leading `Item { Layout.fillWidth: true }`.
import QtQuick
import QtQuick.Layouts
import qs

RowLayout {
    Layout.fillWidth: true
    Layout.leftMargin: Theme.padL
    Layout.rightMargin: Theme.padR
    Layout.topMargin: Theme.actPad
    Layout.bottomMargin: Theme.actPad
    Layout.preferredHeight: Theme.ctlH
    spacing: 8
}
