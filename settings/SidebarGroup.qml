// SidebarGroup.qml
// Small heading above the pages of a category in the sidebar. A click folds
// them in, then it shows whether the open page is among them.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: group
    property string title
    property bool expanded: true
    property bool selected: false       // the open page is folded in here
    signal clicked()
    readonly property color ink: selected ? Theme.accent
        : mouse.containsMouse ? Theme.text : Theme.textMuted

    height: 32
    // ---------- Properties ----------

    // ---------- Group Title ----------
    Text {
        anchors {
            left: parent.left
            leftMargin: 16
            bottom: parent.bottom
            bottomMargin: 6
        }
        text: group.title
        color: group.ink
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeSmall
        font.weight: Font.Bold
        font.letterSpacing: 1
    }
    // ---------- Group Title ----------

    // ---------- Arrow ----------
    Text {
        anchors {
            right: parent.right
            rightMargin: 18
            bottom: parent.bottom
            bottomMargin: 6
        }
        opacity: mouse.containsMouse || !group.expanded ? 1 : 0
        text: "\uf105"
        rotation: group.expanded ? 90 : 0
        color: group.ink
        font.family: Theme.fontIcon
        font.pixelSize: Theme.fontSizeNormal

        Behavior on opacity {
            NumberAnimation { duration: Theme.animMed }
        }
        Behavior on rotation {
            NumberAnimation { duration: Theme.animMed }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: group.clicked()
    }
    // ---------- Arrow ----------
}
