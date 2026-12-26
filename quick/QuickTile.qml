// QuickTile.qml
// One button of the quick menu: icon with its name below. Highlighted while "on".

import QtQuick
import qs
import qs.settings.controls

Rectangle {
    id: tile
    property string icon
    property string label
    property bool on: false
    property bool danger: false     // red, for things that cannot be undone
    signal clicked()

    height: 60
    radius: Theme.corner(20)
    readonly property color base: on ? Theme.accent : Theme.surface
    color: base
    opacity: enabled ? 1 : 0.5

    Behavior on color {
        ColorAnimation { duration: Theme.animMed }
    }

    // ---------- Icon and Name ----------
    Column {
        anchors.centerIn: parent
        width: parent.width - 8
        spacing: 4

        // The font leaves uneven space left and right of its icons, so the middle
        // of what is visible is placed in the middle. Measured much larger,
        // because the result is rounded to whole pixels.
        Item {
            width: parent.width
            height: glyph.height

            TextMetrics {
                id: shape
                readonly property int factor: 20
                font.family: glyph.font.family
                font.pixelSize: glyph.font.pixelSize * factor
                text: tile.icon
            }

            SettingsText {
                id: glyph
                readonly property rect ink: shape.tightBoundingRect
                x: parent.width / 2 - (ink.x + ink.width / 2) / shape.factor
                text: tile.icon
                color: tile.danger ? Theme.error : tile.on ? Theme.accentText : Theme.accent
                font.pixelSize: 19
            }
        }

        SettingsText {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: tile.label
            color: tile.danger ? Theme.error : tile.on ? Theme.accentText : Theme.text
            font.pixelSize: Theme.fontSizeSmall
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.clicked()
    }
}
