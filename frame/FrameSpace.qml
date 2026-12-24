// FrameSpace.qml
// Invisible window that keeps other windows away from one screen edge.

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs

PanelWindow {
    implicitWidth: 1
    implicitHeight: 1
    color: "transparent"
    exclusiveZone: Theme.frameWidth
    WlrLayershell.namespace: "quickshell-frame-space"
    WlrLayershell.layer: WlrLayer.Bottom
    mask: Region {}
}
