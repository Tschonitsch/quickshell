// ClaudePopout.qml
// All plan limits of Claude with the time they start again.

// ---------- Imports ----------
import QtQuick
import qs
import qs.settings.panels
import qs.bar
import qs.bar.popouts
import qs.config
// ---------- Imports ----------

PopoutPage {
    // ---------- Properties ----------
    id: page
    title: "Claude Usage"
    icon: "\udb81\udea9"
    // ---------- Properties ----------

    // ---------- Limit ----------
    Repeater {
        model: ClaudeUsage.limits

        Column {
            id: limit
            required property var modelData
            readonly property color tint: modelData.percent >= 90 ? Theme.error : Theme.accent
            width: parent.width
            spacing: 7
            bottomPadding: 6

            PopoutRow {
                label: limit.modelData.name.replace(" (all models)", "")
                value: limit.modelData.percent + "%"
                valueColor: limit.modelData.percent >= 90 ? Theme.error : Theme.text
            }

            // ---------- Usage Bar ----------
            Rectangle {
                width: parent.width
                height: 8
                radius: Theme.corner(4)
                color: Theme.surfaceHi

                Rectangle {
                    width: Math.max(parent.height, parent.width * Math.min(100, limit.modelData.percent) / 100)
                    height: parent.height
                    radius: Theme.corner(4)
                    color: limit.tint
                }
            }

            BarText {
                visible: limit.modelData.resets !== ""
                text: "Resets " + TimeText.inside(limit.modelData.resets)
                color: Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }
            // ---------- Usage Bar ----------
        }
    }
    // ---------- Limit ----------

    // ---------- Last Update ----------
    PopoutRow {
        label: ClaudeUsage.error !== "" ? "Could not refresh" : "Updated"
        value: TimeText.time(ClaudeUsage.updated)
    }
    // ---------- Last Update ----------
}
