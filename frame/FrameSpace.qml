// FrameSpace.qml
// Invisible window that keeps other windows away from one screen edge.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
// ---------- Imports ----------

PanelWindow {
    // ---------- Properties ----------
    implicitWidth: 1
    implicitHeight: 1
    color: "transparent"
    exclusiveZone: Theme.frameWidth
    WlrLayershell.namespace: "quickshell-frame-space"
    WlrLayershell.layer: WlrLayer.Bottom
    mask: Region {}
    // ---------- Properties ----------
}
