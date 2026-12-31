// EntryRow.qml
// One appointment or note. A note is larger and has a circle to check it off.
// It shows one line, a click on a longer one opens all of it.
// Under the mouse it shows a pencil and a cross. The pencil changes it, Enter
// saves and Esc does not. The cross removes it; a repeated appointment asks once
// more, as all of them go. An open note of a TodoList also shows a grip to drag
// it with.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: row
    property string label               // time or day in front of the text
    property string text
    property bool checkable: false
    property bool done: false
    property bool repeats: false
    property string draft: text         // what the pencil puts into the field
    property bool editing: false
    property bool expanded: false       // all of a long note
    property bool draggable: false      // shows the grip under the mouse
    property bool dragging: false
    property bool quiet: false          // no grip and icons while another row is dragged
    // The grip, the pencil and the cross show only on the row under the mouse.
    readonly property bool pointed: dragging || hover.hovered && !quiet
    signal grabbed(real y)              // the pointer, in the parent of the row
    signal moved(real y)
    signal dropped()
    signal canceled()
    signal edited(string text)
    signal toggled()
    signal removed()

    implicitHeight: checkable ? Math.max(44, content.implicitHeight + 16) : Math.max(30, content.implicitHeight + 10)
    // ---------- Properties ----------

    // ---------- Start Editing ----------
    function startEditing() {
        field.text = draft;
        editing = true;
        field.forceActiveFocus();
        field.selectAll();
    }
    // ---------- Start Editing ----------

    // ---------- Hover ----------
    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (!hovered)
                cross.asking = false;
        }
    }
    // ---------- Hover ----------

    // ---------- Drag Shadow ----------
    // Lifts the row that is being dragged off the others.
    Rectangle {
        visible: row.dragging
        anchors.fill: parent
        radius: Theme.corner(10)
        color: Theme.surfaceHi
        border.width: 2
        border.color: Theme.accent
    }
    // ---------- Drag Shadow ----------

    // ---------- Circle ----------
    Rectangle {
        id: circle
        visible: row.checkable
        x: 24
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        height: 20
        radius: Theme.corner(10)
        color: row.done ? Theme.accent : "transparent"
        border.width: 2
        border.color: Theme.accent

        Text {
            anchors.centerIn: parent
            visible: row.done
            text: "\uf00c"
            font.family: Theme.fontBar
            color: Theme.accentText
            font.pixelSize: 11
        }
    }

    // Only the circle checks a note off.
    MouseArea {
        enabled: row.checkable && !row.editing
        visible: enabled
        anchors {
            fill: circle
            margins: -8
        }
        cursorShape: Qt.PointingHandCursor
        onClicked: row.toggled()
    }

    // Beside the circle a click opens and closes a long note. Below the other
    // areas, so they come first.
    MouseArea {
        z: -1
        enabled: row.checkable && !row.editing && (row.expanded || content.truncated)
        anchors.fill: parent
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: row.expanded = !row.expanded
    }
    // ---------- Circle ----------

    // ---------- Grip ----------
    Grid {
        x: 9
        anchors.verticalCenter: parent.verticalCenter
        visible: row.draggable && !row.editing && row.pointed
        columns: 2
        spacing: 3

        Repeater {
            model: 6

            Rectangle {
                width: 2
                height: 2
                radius: 1
                color: row.dragging || grip.containsMouse ? Theme.accent : Theme.textMuted
            }
        }
    }

    MouseArea {
        id: grip
        enabled: row.draggable && !row.editing
        visible: enabled
        width: 22
        height: parent.height
        hoverEnabled: true
        preventStealing: true           // the list around it must not scroll
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        function at(mouse) {
            return mapToItem(row.parent, mouse.x, mouse.y).y;
        }
        onPressed: mouse => row.grabbed(at(mouse))
        onPositionChanged: mouse => {
            if (pressed)
                row.moved(at(mouse));
        }
        onReleased: row.dropped()
        onCanceled: row.canceled()
    }
    // ---------- Grip ----------

    // ---------- Text ----------
    Text {
        id: time
        visible: row.label !== "" && !row.editing
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        text: row.label
        color: Theme.accent
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeSmall
        font.weight: Font.DemiBold
    }

    Text {
        id: content
        anchors {
            left: parent.left
            leftMargin: row.checkable ? 54 : time.visible ? time.x + time.width + 12 : 10
            right: pencil.left
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        visible: !row.editing
        text: row.text
        textFormat: Text.PlainText
        wrapMode: !row.checkable || row.expanded ? Text.Wrap : Text.NoWrap
        maximumLineCount: !row.checkable ? 3 : row.expanded ? 1000 : 1
        elide: Text.ElideRight
        color: row.done ? Theme.textMuted : Theme.text
        font.family: Theme.fontMono
        font.pixelSize: row.checkable ? Theme.fontSizeLarge : Theme.fontSizeNormal
        font.strikeout: row.done
    }
    // ---------- Text ----------

    // ---------- Edit ----------
    Rectangle {
        visible: row.editing
        anchors {
            fill: parent
            topMargin: 2
            bottomMargin: 2
            leftMargin: row.checkable ? 48 : 4
            rightMargin: cross.width + 20
        }
        radius: Theme.corner(10)
        color: Theme.surfaceHi
        border.width: 2
        border.color: Theme.accent

        TextInput {
            id: field
            anchors {
                fill: parent
                leftMargin: 8
                rightMargin: 8
            }
            clip: true
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            color: Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.accentText
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
            onActiveFocusChanged: {
                if (!activeFocus)
                    row.editing = false;
            }
            onAccepted: {
                const typed = text.trim();
                row.editing = false;
                if (typed !== "" && typed !== row.draft)
                    row.edited(typed);
            }
            Keys.onEscapePressed: row.editing = false
        }
    }

    Text {
        id: pencil
        anchors {
            right: cross.left
            rightMargin: 14
            verticalCenter: parent.verticalCenter
        }
        visible: !row.editing
        text: "\uf040"
        font.family: Theme.fontBar
        font.pixelSize: Theme.fontSizeSmall
        color: pencilMouse.containsMouse ? Theme.accent : Theme.textMuted
        opacity: row.pointed ? 1 : 0     // keeps its room, so the text does not jump

        MouseArea {
            id: pencilMouse
            anchors {
                fill: parent
                margins: -7
            }
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: row.startEditing()
        }
    }
    // ---------- Edit ----------

    // ---------- Remove ----------
    Text {
        id: cross
        font.family: Theme.fontBar
        property bool asking: false
        anchors {
            right: parent.right
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        text: asking ? "Remove all?" : row.pointed || !row.repeats ? "\uf00d" : "\uf01e"
        color: asking || crossMouse.containsMouse ? Theme.error : Theme.textMuted
        opacity: row.pointed || row.repeats ? 1 : 0
        font.pixelSize: Theme.fontSizeSmall

        MouseArea {
            id: crossMouse
            anchors {
                fill: parent
                margins: -7
            }
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (row.repeats && !cross.asking)
                    cross.asking = true;
                else
                    row.removed();
            }
        }
    }
    // ---------- Remove ----------
}
