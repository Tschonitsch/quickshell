// SettingsSlider.qml
// Horizontal slider from 0 to 100 in one piece: a round, solid bar that fills
// from the left, like the sliders at the screen edge. Children are placed at
// the end of the fill, e.g. an icon, and move with it. The mouse wheel is left
// alone on purpose, so scrolling the page never changes a value.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: slider
    property int value: -1              // -1 = value not known yet
    signal moved(real value)
    property string icon                // shown at the end of the fill
    default property alias knobContent: knob.data

    readonly property real level: Math.max(0, value) / 100
    // At 0 a circle remains that holds the icon.
    readonly property real travel: width - height

    width: parent ? parent.width : implicitWidth
    implicitWidth: 300
    implicitHeight: 40
    radius: Theme.corner(height / 2)
    color: Theme.surfaceHi
    // ---------- Properties ----------

    // ---------- Fill ----------
    Rectangle {
        width: slider.height + slider.travel * slider.level
        height: parent.height
        radius: Theme.corner(height / 2)
        color: Theme.accent

        Behavior on width {
            SmoothedAnimation { duration: 120; velocity: -1 }
        }

        // ---------- Icon ----------
        Item {
            id: knob
            anchors.right: parent.right
            width: height
            height: parent.height

            Text {
                anchors.centerIn: parent
                text: slider.icon
                color: Theme.accentText
                font.family: Theme.fontIcon
                font.pixelSize: Theme.fontSizeNormal + 5
            }
        }
        // ---------- Icon ----------
    }
    // ---------- Fill ----------

    // ---------- Percentage ----------
    Text {
        // On the side where the icon is not
        readonly property bool before: slider.value >= 50
        anchors.verticalCenter: parent.verticalCenter
        x: before ? 18 : parent.width - width - 18
        text: slider.value >= 0 ? slider.value + "%" : "–"
        color: before ? Theme.accentText : Theme.text
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeNormal
        font.weight: Font.DemiBold
    }
    // ---------- Percentage ----------

    // ---------- Mouse Input ----------
    MouseArea {
        anchors.fill: parent
        enabled: slider.value >= 0
        preventStealing: true           // dragging must not scroll the page
        cursorShape: Qt.PointingHandCursor

        function apply(mouseX) {
            const position = (mouseX - slider.height / 2) / slider.travel;
            slider.moved(Math.max(0, Math.min(1, position)) * 100);
        }

        onPressed: event => apply(event.x)
        onPositionChanged: event => {
            if (pressed)
                apply(event.x);
        }
    }
    // ---------- Mouse Input ----------
}
