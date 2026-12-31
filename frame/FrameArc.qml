// FrameArc.qml
// Quarter circle to a point, see FramePanel.qml.

// ---------- Imports ----------
import QtQuick
// ---------- Imports ----------

PathArc {
    // ---------- Properties ----------
    property point to
    property real size
    x: to.x
    y: to.y
    radiusX: size
    radiusY: size
    // ---------- Properties ----------
}
