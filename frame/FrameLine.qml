// FrameLine.qml
// Straight line to a point, see FramePanel.qml.

import QtQuick

PathLine {
    property point to
    x: to.x
    y: to.y
}
