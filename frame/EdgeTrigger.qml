// EdgeTrigger.qml
// Strip at a screen edge that opens something when the mouse rests on it. It has
// no window of its own, all of them are part of the frame, see ScreenFrame.qml.

import QtQuick

Item {
    id: trigger
    signal triggered()
    property int delay: 200

    HoverHandler {
        onHoveredChanged: {
            if (hovered)
                timer.restart();
            else
                timer.stop();
        }
    }

    Timer {
        id: timer
        interval: trigger.delay
        onTriggered: trigger.triggered()
    }
}
