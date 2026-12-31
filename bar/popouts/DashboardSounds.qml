// DashboardSounds.qml
// Background sounds: one card per sound. A click turns it on or off, the slider
// sets how loud it is. They go on playing while the dashboard is closed.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: page
    readonly property int spacing: 10
    // ---------- Properties ----------

    // ---------- Head ----------
    Item {
        id: head
        width: parent.width
        height: 34

        SettingsText {
            x: 4
            anchors.verticalCenter: parent.verticalCenter
            text: SoundStore.count === 0 ? "All quiet" : SoundStore.count + " playing"
            color: Theme.textMuted
        }

        SettingsButton {
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
            }
            visible: SoundStore.count > 0
            text: "Stop all"
            onClicked: SoundStore.stopAll()
        }
    }
    // ---------- Head ----------

    // ---------- Sounds ----------
    Grid {
        // ---------- Properties ----------
        id: grid
        anchors {
            top: head.bottom
            topMargin: page.spacing
            bottom: parent.bottom
        }
        width: parent.width
        columns: 3
        spacing: page.spacing
        // ---------- Properties ----------

        // ---------- Card ----------
        Repeater {
            // ---------- Properties ----------
            model: SoundStore.sounds
            // ---------- Properties ----------

            // ---------- Card ----------
            Rectangle {
                // ---------- Properties ----------
                id: card
                required property var modelData
                readonly property bool on: !!SoundStore.playing[modelData.id]
                width: (grid.width - 2 * grid.spacing) / 3
                height: (grid.height - 2 * grid.spacing) / 3
                radius: Theme.corner(20)
                color: on ? Qt.tint(Theme.surface, Qt.alpha(Theme.accent, mouse.containsMouse ? 0.24 : 0.18))
                    : mouse.containsMouse ? Theme.surfaceHi : Theme.surface
                // ---------- Properties ----------

                // ---------- Mouse ----------
                Behavior on color {
                    ColorAnimation { duration: Theme.animMed }
                }
                // ---------- Mouse ----------

                // ---------- Mouse ----------
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: SoundStore.toggle(card.modelData.id)
                }
                // ---------- Mouse ----------

                // ---------- Symbol ----------
                SettingsText {
                    id: symbol
                    x: 16
                    y: 14
                    width: 30
                    text: String.fromCodePoint(card.modelData.icon)
                    color: card.on ? Theme.accent : Theme.textMuted
                    font.family: Theme.fontIcon
                    font.pixelSize: 26
                }
                // ---------- Symbol ----------

                // ---------- Sound Name ----------
                SettingsText {
                    anchors {
                        left: symbol.right
                        leftMargin: 10
                        verticalCenter: symbol.verticalCenter
                    }
                    text: card.modelData.name
                    font.weight: Font.Bold
                }
                // ---------- Sound Name ----------

                // ---------- On or Off ----------
                SettingsText {
                    anchors {
                        right: parent.right
                        rightMargin: 16
                        verticalCenter: symbol.verticalCenter
                    }
                    text: card.on ? "on" : "off"
                    color: card.on ? Theme.accent : Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }
                // ---------- On or Off ----------

                // ---------- Settings Slider ----------
                SettingsSlider {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                        margins: 14
                    }
                    width: undefined
                    height: 30
                    opacity: card.on ? 1 : 0.6
                    value: SoundStore.level(card.modelData.id)
                    icon: "\uf028"
                    onMoved: value => SoundStore.setLevel(card.modelData.id, value)
                }
                // ---------- Settings Slider ----------
            }
            // ---------- Card ----------
        }
        // ---------- Card ----------
    }
    // ---------- Sounds ----------
}
