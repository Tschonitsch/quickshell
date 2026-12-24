// FrameArc.qml
// Quarter circle to a point, see FramePanel.qml.

import QtQuick

PathArc {
    property point to
    property real size
    x: to.x
    y: to.y
    radiusX: size
    radiusY: size
}
