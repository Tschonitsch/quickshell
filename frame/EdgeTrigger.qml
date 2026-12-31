// EdgeTrigger.qml
// Strip at a screen edge that opens something when the mouse rests on it. It has
// no window of its own, all of them are part of the frame, see ScreenFrame.qml.

// ---------- Imports ----------
import QtQuick
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: trigger
    signal triggered()
    property int delay: 200
    // ---------- Properties ----------

    // ---------- Hover Handler ----------
    HoverHandler {
        onHoveredChanged: {
            if (hovered)
                timer.restart();
            else
                timer.stop();
        }
    }
    // ---------- Hover Handler ----------

    // ---------- Delay Timer ----------
    Timer {
        id: timer
        interval: trigger.delay
        onTriggered: trigger.triggered()
    }
    // ---------- Delay Timer ----------
}
