// BrightnessIcon.qml
// Icon that morphs from a moon into a sun with growing rays as the brightness
// rises. Drawn, so no icon font is needed.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: icon
    // ---------- Properties ----------

    // ---------- Interface ----------
    property int percent: 0
    property int moonBelow: 15                  // shows the moon below this value
    property color ink: Theme.accentText
    property color background: Theme.accent     // must match what is behind the icon

    readonly property real level: Math.max(0, percent) / 100
    readonly property bool night: percent < moonBelow

    width: 26
    height: 26
    // ---------- Interface ----------

    // ---------- Sun Core and Moon Disc ----------
    Rectangle {
        anchors.centerIn: parent
        width: icon.night ? 20 : 9 + 3 * icon.level
        height: width
        radius: width / 2
        color: icon.ink

        Behavior on width {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }
    }
    // ---------- Sun Core and Moon Disc ----------

    // ---------- Crescent Cutout ----------
    Rectangle {
        x: 10
        width: 16
        height: 16
        radius: 8
        color: icon.background
        scale: icon.night ? 1 : 0
        transformOrigin: Item.TopRight

        Behavior on scale {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }
    }
    // ---------- Crescent Cutout ----------

    // ---------- Sun Rays ----------
    Repeater {
        model: 8

        Item {
            required property int index
            anchors.fill: parent
            rotation: index * 45

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                // The inner edge stays fixed, the rays grow outwards.
                y: 5 - height
                width: 2.5
                height: icon.night ? 0 : 2.5 + 3 * icon.level
                radius: width / 2
                color: icon.ink
                antialiasing: true

                Behavior on height {
                    NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                }
            }
        }
    }
    // ---------- Sun Rays ----------
}
