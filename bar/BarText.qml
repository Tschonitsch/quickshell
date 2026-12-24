// BarText.qml
// Text and icons in the bar. The "Propo" font variant draws icons at their
// natural width.

import QtQuick
import qs

Text {
    color: Theme.accent
    font.family: Theme.fontBar
    font.pixelSize: Theme.fontSizeBar
    textFormat: Text.PlainText
    // No colored edges on the transparent bar
    renderType: Text.CurveRendering
    verticalAlignment: Text.AlignVCenter
}
