// BarText.qml
// Text and icons in the bar. The "Propo" font variant draws icons at their
// natural width.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Text {
    // ---------- Properties ----------
    color: Theme.accent
    font.family: Theme.fontBar
    font.pixelSize: Theme.fontSizeBar
    textFormat: Text.PlainText
    // No colored edges on the transparent bar
    renderType: Text.CurveRendering
    verticalAlignment: Text.AlignVCenter
    // ---------- Properties ----------
}
