// QuickClipboard.qml
// The last copied texts. A click copies one again.

import QtQuick
import Quickshell
import qs
import qs.quick
import qs.settings.controls

Rectangle {
    id: card
    signal copied()
    readonly property int padding: 14
    radius: Theme.corner(20)
    color: Theme.surface

    // ---------- Title ----------
    Item {
        id: head
        x: card.padding
        y: 10
        width: parent.width - 2 * card.padding
        height: 32

        SettingsText {
            anchors.verticalCenter: parent.verticalCenter
            text: "Clipboard"
            font.weight: Font.Bold
        }

        SettingsButton {
            visible: ClipboardStore.entries.length > 0
            anchors.right: parent.right
            text: "Clear"
            onClicked: ClipboardStore.clear()
        }
    }

    SettingsText {
        visible: ClipboardStore.entries.length === 0
        anchors.centerIn: list
        text: "Nothing copied yet"
        color: Theme.textMuted
    }

    // ---------- Texts ----------
    ListView {
        id: list
        anchors {
            top: head.bottom
            topMargin: 6
            bottom: parent.bottom
            bottomMargin: 10
            left: parent.left
            right: parent.right
            margins: 8
        }
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel {
            values: ClipboardStore.entries
        }

        delegate: Rectangle {
            id: row
            required property string modelData
            width: list.width
            height: 34
            radius: Theme.corner(12)
            color: hover.hovered ? Theme.surfaceHi : "transparent"

            HoverHandler {
                id: hover
                cursorShape: Qt.PointingHandCursor
            }

            SettingsText {
                anchors {
                    left: parent.left
                    leftMargin: 8
                    right: remove.left
                    rightMargin: 6
                    verticalCenter: parent.verticalCenter
                }
                // One line, and plain: copied text may contain markup.
                text: row.modelData.slice(0, 200).trim().replace(/\s+/g, " ")
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font.pixelSize: Theme.fontSizeSmall
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    ClipboardStore.copy(row.modelData);
                    card.copied();
                }
            }

            // ---------- Remove ----------
            SettingsText {
                id: remove
                anchors {
                    right: parent.right
                    rightMargin: 10
                    verticalCenter: parent.verticalCenter
                }
                opacity: hover.hovered ? 1 : 0
                text: "\uf00d"
                color: Theme.textMuted
                font.family: Theme.fontIcon

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -8
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ClipboardStore.remove(row.modelData)
                }
            }
        }
    }
}
