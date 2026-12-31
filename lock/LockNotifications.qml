// LockNotifications.qml
// Which apps have sent notifications and how many. Anyone can see the lock
// screen, so nothing of what is written in them.

// ---------- Imports ----------
import QtQuick
import qs
import qs.lock
import qs.settings.controls
// ---------- Imports ----------

LockTile {
    // ---------- Properties ----------
    id: tile
    required property var apps          // [{ name, count }]
    readonly property int total: apps.reduce((sum, app) => sum + app.count, 0)
    readonly property int rowHeight: 48
    readonly property int fitting: Math.max(0, Math.floor((height - 2 * padding - title.height - 6) / (rowHeight + 8)))
    // ---------- Properties ----------

    // ---------- Title ----------
    SettingsText {
        id: title
        visible: tile.total > 0
        text: tile.total === 1 ? "1 notification" : tile.total + " notifications"
        color: Theme.textDim
        font.weight: Font.DemiBold
    }
    // ---------- Title ----------

    // ---------- Empty ----------
    Column {
        visible: tile.total === 0
        anchors.centerIn: parent
        spacing: 12

        SettingsText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "\uf0f3"
            color: Theme.textMuted
            font.family: Theme.fontIcon
            font.pixelSize: 40
        }

        SettingsText {
            text: "No notifications"
            color: Theme.textMuted
        }
    }
    // ---------- Empty ----------

    // ---------- Apps ----------
    Column {
        anchors {
            left: parent.left
            right: parent.right
            top: title.bottom
            topMargin: 14
        }
        spacing: 8

        Repeater {
            model: tile.apps.slice(0, tile.fitting)

            Rectangle {
                id: row
                required property var modelData
                width: parent.width
                height: tile.rowHeight
                radius: Theme.corner(height / 2)
                color: Theme.surfaceHi

                SettingsText {
                    anchors {
                        left: parent.left
                        leftMargin: 18
                        right: badge.left
                        rightMargin: 10
                        verticalCenter: parent.verticalCenter
                    }
                    text: row.modelData.name
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                }

                Rectangle {
                    id: badge
                    anchors {
                        right: parent.right
                        rightMargin: 10
                        verticalCenter: parent.verticalCenter
                    }
                    width: Math.max(height, number.width + 16)
                    height: 28
                    radius: Theme.corner(height / 2)
                    color: Theme.accent

                    SettingsText {
                        id: number
                        anchors.centerIn: parent
                        text: row.modelData.count
                        color: Theme.accentText
                        font.weight: Font.Bold
                    }
                }
            }
        }
    }
    // ---------- Apps ----------
}
