// RemoveStrip.qml
// The x of a notification in the center: a narrow strip at the right edge, which
// widens while the mouse is over the notification.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: strip
    property bool wide: false
    property real corner: 0             // the rounding of what it sits on
    signal clicked()

    width: wide ? 44 : 10
    clip: true
    // ---------- Properties ----------

    // ---------- Width Animation ----------
    Behavior on width {
        NumberAnimation { duration: Theme.animMed; easing.type: Easing.OutCubic }
    }
    // ---------- Width Animation ----------

    // ---------- Strip Background ----------
    // Wider than the strip and cut off, so it has exactly the rounding of the box.
    // Narrower than that, a rectangle would stick out at the corners.
    Rectangle {
        anchors {
            top: parent.top
            bottom: parent.bottom
            right: parent.right
        }
        width: Math.max(44, strip.corner * 2)
        radius: strip.corner
        color: mouse.containsMouse ? Qt.tint(Theme.surfaceHi, Qt.alpha(Theme.error, 0.3))
            : Theme.surfaceHi

        Behavior on color {
            ColorAnimation { duration: Theme.animMed }
        }
    }
    // ---------- Strip Background ----------

    // ---------- Cross Icon ----------
    Text {
        anchors.centerIn: parent
        visible: strip.wide
        text: "\uf00d"
        color: Theme.error
        font.family: Theme.fontIcon
        font.pixelSize: Theme.fontSizeLarge
    }
    // ---------- Cross Icon ----------

    // ---------- Mouse ----------
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: strip.clicked()
    }
    // ---------- Mouse ----------
}
