// WheelSteps.qml
// Reports whole steps of the mouse wheel over its parent, positive is up.
// Touchpads send many small steps, so they are added up.

import QtQuick

WheelHandler {
    id: wheel
    property real collected: 0
    signal stepped(int steps)

    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onWheel: event => {
        collected += event.angleDelta.y;
        const steps = Math.trunc(collected / 120);
        collected -= steps * 120;
        if (steps !== 0)
            stepped(steps);
    }
}
