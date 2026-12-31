// SettingsDropdown.qml
// Setting with many options [{ label, value }]. The list opens below the row.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: dropdown
    property string icon
    property string label
    property string description
    property var options: []
    property var value
    property bool open: false
    signal selected(var value)

    width: parent ? parent.width : implicitWidth
    spacing: 8
    // ---------- Properties ----------

    // ---------- Current Option ----------
    SettingsRow {
        icon: dropdown.icon
        label: dropdown.label
        description: dropdown.description

        SettingsButton {
            text: (dropdown.options.find(option => option.value === dropdown.value)?.label ?? dropdown.value ?? "–")
                + (dropdown.open ? "  \uf077" : "  \uf078")
            onClicked: dropdown.open = !dropdown.open
        }
    }
    // ---------- Current Option ----------

    // ---------- List ----------
    Rectangle {
        visible: dropdown.open
        width: parent.width
        height: Math.min(list.contentHeight, 238) + 12
        radius: Theme.corner(16)
        color: Theme.surfaceHi

        ListView {
            id: list
            anchors.fill: parent
            anchors.margins: 6
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: dropdown.options
            onVisibleChanged: positionViewAtIndex(
                Math.max(0, dropdown.options.findIndex(option => option.value === dropdown.value)), ListView.Center)

            delegate: Rectangle {
                id: entry
                required property var modelData
                readonly property bool current: modelData.value === dropdown.value
                width: list.width
                height: 34
                radius: Theme.corner(12)
                color: current ? Theme.accent : mouse.containsMouse ? Theme.hovered(Theme.surfaceHi) : "transparent"

                SettingsText {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 14
                    text: entry.modelData.label
                    color: entry.current ? Theme.accentText : Theme.text
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        dropdown.open = false;
                        dropdown.selected(entry.modelData.value);
                    }
                }
            }
        }
    }
    // ---------- List ----------
}
