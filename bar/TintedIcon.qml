// TintedIcon.qml
// Icon of a program in two colors: its dark parts take the background, the
// bright ones the accent color or another one.

import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import qs

Item {
    id: tinted
    property alias source: image.source
    readonly property alias status: image.status
    property color ink: Theme.accent
    property int size: 18
    implicitWidth: size
    implicitHeight: size

    IconImage {
        id: image
        anchors.fill: parent
        implicitSize: tinted.size
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: image
        colorization: 1
        colorizationColor: tinted.ink
        brightness: 0.25
        contrast: 0.3
    }
}
