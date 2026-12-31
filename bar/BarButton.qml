// BarButton.qml
// Clickable text or icon in the bar, optionally with a panel that
// opens while the mouse is over it. A symbol button shows one icon, in a ring if
// the rings are on, with an optional value next to it.

// ---------- Imports ----------
import QtQuick
import qs
import qs.config
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: button
    property alias text: label.text
    property alias color: label.color
    property alias pixelSize: label.font.pixelSize
    property real textWidth: label.implicitWidth
    property Component details: null    // content of the panel
    property var popouts: null          // BarPopout that shows it
    signal clicked(int mouseButton)
    signal scrolled(int steps)      // positive is up

    property int padding: symbol ? 7 : 9             // on both sides

    property bool symbol: false         // "text" is then only the icon
    property real ringFraction: 0       // of the ring, 0 to 1
    property string value               // always next to the icon
    property string status              // only there if the numbers are on
    readonly property string shownValue: value || (Config.bar.numbers ? status : "")

    implicitWidth: (symbol ? glyph.width + (shownValue ? 6 + number.width : 0) : textWidth) + 2 * padding
    implicitHeight: parent ? parent.height : 29
    // ---------- Properties ----------

    // ---------- Label ----------
    BarText {
        id: label
        visible: !button.symbol
        font.pixelSize: Theme.fontSizeBar + 4      // most are single icons
        anchors.centerIn: parent
        width: button.textWidth
        height: parent.height
        opacity: mouse.containsMouse ? 0.75 : 1
    }
    // ---------- Label ----------

    // ---------- Glyph ----------
    Item {
        id: glyph
        visible: button.symbol
        x: button.padding
        anchors.verticalCenter: parent.verticalCenter
        width: Config.bar.rings ? 24 : 18
        height: 24
        opacity: label.opacity

        LoadRing {
            visible: Config.bar.rings
            icon: button.symbol ? button.text : ""
            fraction: button.ringFraction
            color: label.color
        }

        CenteredIcon {
            visible: !Config.bar.rings
            anchors.verticalCenter: parent.verticalCenter
            text: button.symbol ? button.text : ""
            color: label.color
            font.pixelSize: Theme.fontSizeBar + 3
        }
    }
    // ---------- Glyph ----------

    // ---------- Digits ----------
    TextMetrics {
        id: digits
        font: number.font
        text: "100"
    }
    // ---------- Digits ----------

    // ---------- Number ----------
    BarText {
        id: number
        visible: button.symbol && button.shownValue !== ""
        anchors {
            left: glyph.right
            leftMargin: 6
            verticalCenter: parent.verticalCenter
        }
        // Always room for three digits, so that the bar does not move
        width: Math.max(Math.ceil(digits.advanceWidth), implicitWidth)
        text: button.shownValue
        color: label.color
        opacity: label.opacity
    }
    // ---------- Number ----------

    // ---------- Mouse ----------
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
    // ---------- Mouse ----------
}
