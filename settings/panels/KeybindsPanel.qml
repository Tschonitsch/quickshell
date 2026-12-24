// KeybindsPanel.qml
// All shortcuts in two tabs: those of Hyprland and those of Quickshell.

import QtQuick
import qs
import qs.settings.controls
import qs.settings.panels

Column {
    id: panel
    spacing: 14
    property int tab: 0

    KeybindStore {
        id: store
    }

    // ---------- Tabs ----------
    Row {
        spacing: 6

        Repeater {
            model: ["Hyprland", "Quickshell"]

            SettingsButton {
                required property string modelData
                required property int index
                text: modelData
                selected: panel.tab === index
                onClicked: panel.tab = index
            }
        }
    }

    SettingsText {
        visible: store.error !== ""
        text: store.error
        color: Theme.textMuted
    }

    // ---------- Hyprland ----------
    Column {
        visible: panel.tab === 0
        width: parent.width
        spacing: 12

        Repeater {
            model: store.groups

            KeybindCard {
                required property string modelData
                title: modelData
                binds: store.binds.filter(bind => bind.group === modelData)
                visible: binds.length > 0
            }
        }
    }

    // ---------- Quickshell ----------
    Column {
        visible: panel.tab === 1
        width: parent.width
        spacing: 12

        KeybindCard {
            title: "Everywhere"
            binds: store.binds.filter(bind => bind.quickshell)
            visible: binds.length > 0
        }

        Repeater {
            model: store.windowKeys

            KeybindCard {
                required property var modelData
                title: modelData.title
                binds: modelData.binds
            }
        }
    }
}
