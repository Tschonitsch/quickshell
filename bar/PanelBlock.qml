// PanelBlock.qml
// Moves one part of a panel from outside to its place, for the animation
// "blocks", see PanelMotion.qml.

// ---------- Imports ----------
import QtQuick
import qs.bar
// ---------- Imports ----------

Translate {
    // ---------- Properties ----------
    property Item panel: null           // with "style" and "reveal"
    property int order: 0
    // A panel with "blockFrom" has one direction for all parts.
    readonly property var from: panel?.blockFrom ? [panel.blockFrom.x, panel.blockFrom.y]
        : [[-1, 0], [1, 0], [0, 1], [-1, 1], [1, 1]][order % 5]
    // Each part starts a little after the one before it. On a frame panel they
    // come all the way from the edge and stay behind it while it grows.
    readonly property real start: Math.min(order, 4) * 0.05
    readonly property bool fromEdge: !!panel?.blockFrom
    readonly property real away: !panel || panel.style !== "blocks" ? 0
        : 1 - PanelMotion.smooth(PanelMotion.part(panel.reveal,
            (fromEdge ? 0.02 : 0.1) + start, (fromEdge ? 0.68 : 0.8) + start))

    x: from[0] * (fromEdge ? panel.outSize : 140) * away
    y: from[1] * (fromEdge ? panel.outSize : 110) * away
    // ---------- Properties ----------
}
