// EntryRow.qml
// One appointment or note. A note has a circle to check it off. The pencil
// changes it, Enter saves and Esc does not. The cross removes it; a repeated appointment asks once more, as all of them go.

import QtQuick
import qs

Item {
    id: row
    property string label               // time or day in front of the text
    property string text
    property bool checkable: false
    property bool done: false
    property bool repeats: false
    property string draft: text         // what the pencil puts into the field
    property bool editing: false
    signal edited(string text)
    signal toggled()
    signal removed()

    implicitHeight: Math.max(30, content.implicitHeight + 10)

    function startEditing() {
        field.text = draft;
        editing = true;
        field.forceActiveFocus();
        field.selectAll();
    }

    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (!hovered)
                cross.asking = false;
        }
    }

    // ---------- Circle ----------
    Rectangle {
        id: circle
        visible: row.checkable
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 16
        height: 16
        radius: Theme.corner(8)
        color: row.done ? Theme.accent : "transparent"
        border.width: 2
        border.color: Theme.accent

        Text {
            anchors.centerIn: parent
            visible: row.done
            text: "\uf00c"
            font.family: Theme.fontBar
            color: Theme.accentText
            font.pixelSize: 9
        }
    }

    MouseArea {
        enabled: row.checkable && !row.editing
        anchors.fill: parent
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: row.toggled()
    }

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
            leftMargin: row.checkable ? 34 : time.visible ? time.x + time.width + 12 : 10
            right: pencil.left
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        visible: !row.editing
        text: row.text
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        maximumLineCount: 3
        elide: Text.ElideRight
        color: row.done ? Theme.textMuted : Theme.text
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeNormal
        font.strikeout: row.done
    }

    // ---------- Edit ----------
    Rectangle {
        visible: row.editing
        anchors {
            fill: parent
            topMargin: 2
            bottomMargin: 2
            leftMargin: row.checkable ? 28 : 4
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
        opacity: hover.hovered ? 1 : 0.5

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
        text: asking ? "Remove all?" : hover.hovered || !row.repeats ? "\uf00d" : "\uf01e"
        color: asking || crossMouse.containsMouse ? Theme.error : Theme.textMuted
        opacity: hover.hovered || row.repeats ? 1 : 0.5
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
}
