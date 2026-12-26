// BarButton.qml
// Clickable text or icon in the bar, optionally with a panel that
// opens while the mouse is over it. A ringed one shows its icon in a ring
// with an optional value next to it.

import QtQuick
import qs
import qs.config

Item {
    id: button
    property alias text: label.text
    property alias color: label.color
    property alias pixelSize: label.font.pixelSize
    property real textWidth: label.implicitWidth
    property Component details: null    // content of the panel
    property var popouts: null          // BarPopout that shows it
    signal clicked(int mouseButton)
    signal scrolled(int steps)      // positive is up

    property int padding: ringed ? 7 : 9             // on both sides

    property bool ringed: false         // "text" is then only the icon
    property real ringFraction: 0       // of the ring, 0 to 1
    property string value

    implicitWidth: (ringed ? ring.width + (value ? 6 + number.width : 0) : textWidth) + 2 * padding
    implicitHeight: parent ? parent.height : 29

    BarText {
        id: label
        visible: !button.ringed
        font.pixelSize: Theme.fontSizeBar + 4      // most are single icons
        anchors.centerIn: parent
        width: button.textWidth
        height: parent.height
        opacity: mouse.containsMouse ? 0.75 : 1
    }

    LoadRing {
        id: ring
        visible: button.ringed
        x: button.padding
        anchors.verticalCenter: parent.verticalCenter
        icon: button.ringed ? button.text : ""
        fraction: button.ringFraction
        color: label.color
        opacity: label.opacity
        bare: !Config.bar.rings
        implicitWidth: bare ? 18 : 24
        iconSize: bare ? Theme.fontSizeBar + 3 : 12
    }

    TextMetrics {
        id: digits
        font: number.font
        text: "100"
    }

    BarText {
        id: number
        visible: button.ringed && button.value !== ""
        anchors {
            left: ring.right
            leftMargin: 6
            verticalCenter: parent.verticalCenter
        }
        // Always room for three digits, so that the bar does not move
        width: Math.max(Math.ceil(digits.advanceWidth), implicitWidth)
        text: button.value
        color: label.color
        opacity: label.opacity
    }

    MouseArea {
        id: mouse
        property real collected: 0
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onContainsMouseChanged: {
            if (!button.details || !button.popouts)
                return;
            if (containsMouse)
                button.popouts.enter(button, button.details);
            else
                button.popouts.leave(button);
        }
        onClicked: event => button.clicked(event.button)
        // Touchpads send many small steps, so they are added up.
        onWheel: event => {
            collected += event.angleDelta.y;
            const steps = Math.trunc(collected / 120);
            collected -= steps * 120;
            if (steps !== 0)
                button.scrolled(steps);
        }
    }
}
