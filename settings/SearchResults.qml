// SearchResults.qml
// Matches of the search: name, where it is and the keys of a keybind.

// ---------- Imports ----------
import QtQuick
import qs
import qs.settings
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

ListView {
    // ---------- Properties ----------
    id: list
    signal chosen(var entry)
    // ---------- Properties ----------

    // ---------- Choose Current ----------
    function chooseCurrent() {
        if (currentIndex >= 0 && currentIndex < count)
            chosen(model[currentIndex]);
    }
    // ---------- Choose Current ----------

    // ---------- Properties ----------
    clip: true
    spacing: 6
    boundsBehavior: Flickable.StopAtBounds
    highlightMoveDuration: 0
    // ---------- Properties ----------
    // ---------- On Model Changed ----------
    onModelChanged: currentIndex = 0
    // ---------- On Model Changed ----------

    // ---------- Result ----------
    delegate: Rectangle {
        // ---------- Properties ----------
        id: result
        required property var modelData
        required property int index
        readonly property bool selected: ListView.isCurrentItem
        readonly property var page: SettingsRegistry.pages[modelData.page]
        readonly property var leaf: SettingsRegistry.leavesOf(page)[modelData.part]

        width: list.width
        height: 58
        radius: Theme.corner(20)
        color: selected ? Theme.surfaceHi : Theme.surface
        // ---------- Properties ----------

        // ---------- Icon ----------
        Text {
            id: icon
            x: 20
            width: 24
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignHCenter
            text: result.leaf.icon
            color: Theme.accent
            font.family: Theme.fontIcon
            font.pixelSize: Theme.fontSizeXL
        }
        // ---------- Icon ----------

        // ---------- Title and Path ----------
        Column {
            anchors {
                left: icon.right
                leftMargin: 16
                right: keys.left
                rightMargin: 16
                verticalCenter: parent.verticalCenter
            }
            spacing: 3

            SettingsText {
                width: parent.width
                elide: Text.ElideRight
                text: result.modelData.text
            }

            SettingsText {
                width: parent.width
                elide: Text.ElideRight
                text: [[result.page.group, result.page.title,
                        result.leaf.title !== result.page.title ? result.leaf.title : "",
                        result.modelData.section]
                        .filter(part => part !== "").join(" › "), result.modelData.description]
                    .filter(part => part !== "").join(" · ")
                color: Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }
        }
        // ---------- Title and Path ----------

        // ---------- Keys ----------
        KeybindRow {
            id: keys
            anchors {
                right: parent.right
                rightMargin: 20
                verticalCenter: parent.verticalCenter
            }
            width: keysWidth
            keys: result.modelData.keys
        }
        // ---------- Keys ----------

        // ---------- Row Mouse ----------
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPositionChanged: list.currentIndex = result.index
            onClicked: list.chosen(result.modelData)
        }
        // ---------- Row Mouse ----------
    }
    // ---------- Result ----------
}
