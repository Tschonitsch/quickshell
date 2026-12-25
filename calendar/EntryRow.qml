// EntryRow.qml
// One appointment or note. A note has a circle to check it off. The cross
// removes it; a repeated appointment asks once more, as all of them go.

import QtQuick
import qs

Item {
    id: row
    property string label               // time or day in front of the text
    property string text
    property bool checkable: false
    property bool done: false
    property bool repeats: false
    signal toggled()
    signal removed()

    implicitHeight: Math.max(30, content.implicitHeight + 10)

    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (!hovered)
                cross.asking = false;
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.corner(12)
        color: Theme.surfaceHi
        opacity: hover.hovered ? 0.6 : 0

        Behavior on opacity {
            NumberAnimation { duration: Theme.animMed }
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
        enabled: row.checkable
        anchors.fill: parent
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: row.toggled()
    }

    // ---------- Text ----------
    Text {
        id: time
        visible: row.label !== ""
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
            right: cross.left
            rightMargin: 6
            verticalCenter: parent.verticalCenter
        }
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
        opacity: hover.hovered || row.repeats ? 1 : 0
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
