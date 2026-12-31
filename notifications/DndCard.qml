// DndCard.qml
// When Do Not Disturb ends: presets, or moved in steps of 15 minutes.

// ---------- Imports ----------
import QtQuick
import qs
import qs.config
import qs.notifications
import qs.settings.controls
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: card
    readonly property bool on: Config.notifications.doNotDisturb
    readonly property int padding: 12

    implicitHeight: content.height + padding * 2
    radius: Theme.corner(20)
    color: Theme.surface
    // ---------- Properties ----------

    // ---------- Content ----------
    Column {
        // ---------- Properties ----------
        id: content
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: card.padding
        }
        spacing: 12
        // ---------- Properties ----------

        // ---------- State ----------
        Item {
            width: parent.width
            height: 40

            Column {
                anchors {
                    left: parent.left
                    leftMargin: 6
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
                    color: Theme.accent
                    font.pixelSize: Theme.fontSizeSmall
                }
            }

            Row {
                id: steps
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
        // ---------- State ----------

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
                text: "Until " + TimeText.of(7, 0)
                onClicked: NotificationService.dndUntilMorning()
            }

            SettingsButton {
                text: "No limit"
                selected: card.on && Config.notifications.doNotDisturbUntil === 0
                onClicked: NotificationService.setDnd(true)
            }
        }
        // ---------- Presets ----------
    }
    // ---------- Content ----------
}
