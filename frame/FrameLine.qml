// FrameLine.qml
// Straight line to a point, see FramePanel.qml.

// ---------- Imports ----------
import QtQuick
// ---------- Imports ----------

PathLine {
    // ---------- Properties ----------
    property point to
    x: to.x
    y: to.y
    // ---------- Properties ----------
}
