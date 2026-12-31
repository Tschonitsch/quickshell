// QuickTile.qml
// One button of the quick menu: icon with its name below. Highlighted while "on".

// ---------- Imports ----------
import QtQuick
import qs
import qs.settings.controls
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: tile
    property string icon
    property string label
    property bool on: false
    property bool danger: false     // red, for things that cannot be undone
    signal clicked()

    // For QuickTiles.qml. A tile with a name can be dragged to another place
    // while "editing", it then does nothing on a click and can be taken away.
    property string name
    property bool available: true   // false where this computer lacks it
    property bool listed: true      // false once it was taken away
    property bool editing: false
    property bool dragging: false
    signal picked()
    signal moved(real x, real y)
    signal dropped(bool keep)
    signal removed()

    visible: available && listed
    height: 60
    radius: Theme.corner(20)
    readonly property color base: on ? Theme.accent : Theme.surface
    color: base
    border.width: editing ? 2 : 0
    border.color: on ? Theme.text : Qt.alpha(Theme.accent, 0.6)
    opacity: enabled ? 1 : 0.5
    // ---------- Properties ----------

    // ---------- Glide Sideways ----------
    // The others glide out of the way.
    Behavior on x {
        enabled: tile.name !== "" && tile.visible && !tile.dragging
        NumberAnimation { duration: Theme.animMed; easing.type: Easing.OutCubic }
    }
    // ---------- Glide Sideways ----------
    // ---------- Glide Up and Down ----------
    Behavior on y {
        enabled: tile.name !== "" && tile.visible && !tile.dragging
        NumberAnimation { duration: Theme.animMed; easing.type: Easing.OutCubic }
    }
    // ---------- Glide Up and Down ----------

    // ---------- Color Fade ----------
    Behavior on color {
        ColorAnimation { duration: Theme.animMed }
    }
    // ---------- Color Fade ----------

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
        cursorShape: tile.dragging ? Qt.ClosedHandCursor
            : tile.editing ? Qt.OpenHandCursor : Qt.PointingHandCursor
        preventStealing: tile.dragging
        property point start        // where it was pressed
        property bool wasDragged: false

        onPressed: event => {
            start = Qt.point(event.x, event.y);
            wasDragged = false;
        }
        // A few pixels of shaking are still a click.
        onPositionChanged: event => {
            if (!pressed || !tile.editing)
                return;
            if (!tile.dragging) {
                if (Math.hypot(event.x - start.x, event.y - start.y) < 8)
                    return;
                wasDragged = true;
                tile.dragging = true;
                tile.picked();
            }
            const at = mapToItem(tile.parent, event.x, event.y);
            tile.moved(at.x - start.x, at.y - start.y);
        }
        onReleased: {
            if (!tile.dragging)
                return;
            tile.dragging = false;
            tile.dropped(true);
        }
        onCanceled: {
            if (!tile.dragging)
                return;
            tile.dragging = false;
            tile.dropped(false);
        }
        onClicked: {
            if (!tile.editing && !wasDragged)
                tile.clicked();
        }
    }
    // ---------- Icon and Name ----------

    // ---------- Taking Away ----------
    Rectangle {
        visible: tile.editing
        anchors {
            top: parent.top
            right: parent.right
            margins: 4
        }
        width: 18
        height: 18
        radius: width / 2
        color: minus.containsMouse ? Theme.error : Theme.surfaceHi

        SettingsText {
            anchors.centerIn: parent
            text: "\uf068"
            color: minus.containsMouse ? Theme.accentText : Theme.text
            font.pixelSize: 10
        }

        MouseArea {
            id: minus
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.removed()
        }
    }
    // ---------- Taking Away ----------
}
