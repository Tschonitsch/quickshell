// EdgeSlider.qml
// Vertical slider in one piece: a solid bar that fills from the bottom.
// Children are placed at the upper end of the fill, e.g. an icon, and move with
// it.

import QtQuick
import qs

Rectangle {
    id: slider

    // ---------- Interface ----------
    property int percent: -1        // -1 = value not known yet
    property int wheelStep: 2
    readonly property alias pressed: mouse.pressed
    signal moved(real value)
    default property alias icon: iconSlot.data

    // ---------- Derived Values ----------
    readonly property real level: Math.max(0, percent) / 100
    // At 0 % a piece remains that holds the icon.
    readonly property real travel: height - width

    // ---------- Background ----------
    implicitWidth: 48
    implicitHeight: 200
    radius: Theme.corner(width / 2)
    color: Theme.surfaceHi

    // ---------- Fill ----------
    Rectangle {
        id: fill
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: slider.width + slider.travel * slider.level
        radius: Theme.corner(width / 2)
        color: Theme.accent

        Behavior on height {
            SmoothedAnimation { duration: 140; velocity: -1 }
        }

        // ---------- Icon ----------
        Item {
            id: iconSlot
            width: parent.width
            height: width
        }
    }

    // ---------- Percentage ----------
    Text {
        id: label
        // On the side where the icon is not
        readonly property bool below: slider.percent >= 50
        anchors.horizontalCenter: parent.horizontalCenter
        y: below ? parent.height - height - 16 : 16
        text: slider.percent >= 0 ? slider.percent + "%" : "–"
        color: below ? Theme.accentText : Theme.text
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeSmall
        font.weight: Font.DemiBold
    }

    // ---------- Mouse Input ----------
    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: slider.enabled && slider.percent >= 0
        cursorShape: Qt.PointingHandCursor

        // Collects small touchpad steps up to one full notch (120).
        property int wheelRest: 0

        function applyPosition(mouseY) {
            const filled = slider.height - mouseY - slider.width / 2;
            slider.moved(Math.max(0, Math.min(100, filled / slider.travel * 100)));
        }

        onPressed: event => applyPosition(event.y)
        onPositionChanged: event => {
            if (pressed)
                applyPosition(event.y);
        }
        onWheel: event => {
            wheelRest += event.angleDelta.y;
            const steps = Math.trunc(wheelRest / 120);
            if (steps !== 0) {
                wheelRest -= steps * 120;
                slider.moved(slider.percent + steps * slider.wheelStep);
            }
        }
    }
}
