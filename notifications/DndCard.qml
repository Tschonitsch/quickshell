// DndCard.qml
// Do Not Disturb with an optional end: presets, or moved in steps of 15 minutes.

import QtQuick
import qs
import qs.config
import qs.notifications
import qs.settings.controls

Rectangle {
    id: card
    readonly property bool on: Config.notifications.doNotDisturb
    readonly property int padding: 12

    implicitHeight: content.height + padding * 2
    radius: Theme.corner(24)
    color: Theme.surface

    Column {
        id: content
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: card.padding
        }
        spacing: 12

        // ---------- State ----------
        Item {
            width: parent.width
            height: 40

            Rectangle {
                id: bell
                width: 40
                height: 40
                radius: Theme.corner(20)
                color: card.on || bellMouse.containsMouse ? Theme.accent : Theme.surfaceHi

                Text {
                    anchors.centerIn: parent
                    text: card.on ? "\uf1f6" : "\uf0f3"
                    color: card.on || bellMouse.containsMouse ? Theme.accentText : Theme.text
                    font.family: Theme.fontIcon
                    font.pixelSize: Theme.fontSizeXL
                }

                MouseArea {
                    id: bellMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: NotificationService.toggleDnd()
                }
            }

            Column {
                anchors {
                    left: bell.right
                    leftMargin: 12
                    right: steps.left
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
                spacing: 2

                SettingsText {
                    width: parent.width
                    elide: Text.ElideRight
                    text: "Do not disturb"
                    font.weight: Font.DemiBold
                }

                SettingsText {
                    width: parent.width
                    elide: Text.ElideRight
                    text: NotificationService.dndText
                    color: card.on ? Theme.accent : Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }
            }

            Row {
                id: steps
                visible: card.on
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                spacing: 6

                SettingsButton {
                    text: "−15"
                    enabled: Config.notifications.doNotDisturbUntil > 0
                    onClicked: NotificationService.moveDndEnd(-1)
                }

                SettingsButton {
                    text: "+15"
                    onClicked: NotificationService.moveDndEnd(1)
                }
            }
        }

        // ---------- Presets ----------
        Flow {
            width: parent.width
            spacing: 6

            SettingsButton {
                text: "30 min"
                onClicked: NotificationService.dndFor(30)
            }

            SettingsButton {
                text: "1 h"
                onClicked: NotificationService.dndFor(60)
            }

            SettingsButton {
                text: "3 h"
                onClicked: NotificationService.dndFor(180)
            }

            SettingsButton {
                text: "Until 7:00"
                onClicked: NotificationService.dndUntilMorning()
            }

            SettingsButton {
                text: "No limit"
                selected: card.on && Config.notifications.doNotDisturbUntil === 0
                onClicked: NotificationService.setDnd(true)
            }
        }
    }
}
