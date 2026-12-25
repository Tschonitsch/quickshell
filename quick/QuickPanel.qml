// QuickPanel.qml
// Content of the quick menu. Add a setting: another QuickTile in the grid.

import QtQuick
import Quickshell.Bluetooth
import qs
import qs.config
import qs.hypr
import qs.quick
import qs.settings.controls
import qs.wallpaper

Item {
    id: panel
    signal settingsRequested()

    readonly property int padding: 16
    readonly property int gap: 10
    readonly property real tileWidth: (width - 2 * padding - gap) / 2
    implicitWidth: 400
    implicitHeight: content.height + 2 * padding

    function state(on) {
        return on ? "On" : "Off";
    }

    Column {
        id: content
        x: panel.padding
        y: panel.padding
        width: parent.width - 2 * panel.padding
        spacing: 14

        SettingsText {
            text: "Quick settings"
            color: Theme.accent
            font.pixelSize: Theme.fontSizeLarge
            font.weight: Font.Bold
        }

        Grid {
            columns: 2
            spacing: panel.gap

            // ---------- Game Mode ----------
            QuickTile {
                width: panel.tileWidth
                icon: "\uf11b"
                label: "Game mode"
                note: GameMode.error !== "" ? "Failed" : panel.state(on)
                on: GameMode.active
                enabled: !GameMode.busy
                onClicked: GameMode.toggle()
            }

            // ---------- Do Not Disturb ----------
            QuickTile {
                width: panel.tileWidth
                icon: on ? "\uf1f6" : "\uf0f3"
                label: "Do not disturb"
                note: panel.state(on)
                on: Config.notifications.doNotDisturb
                onClicked: Config.notifications.doNotDisturb = !on
            }

            // ---------- Dark Mode ----------
            QuickTile {
                width: panel.tileWidth
                icon: on ? "\uf186" : "\uf185"
                label: "Dark mode"
                note: panel.state(on)
                on: Appearance.mode === "dark"
                onClicked: Appearance.setMode(on ? "light" : "dark")
            }

            // ---------- Status Bar ----------
            QuickTile {
                width: panel.tileWidth
                icon: "\uf2d0"
                label: "Status bar"
                note: panel.state(on)
                on: Config.bar.enabled
                onClicked: Config.bar.enabled = !on
            }

            // ---------- Bluetooth ----------
            QuickTile {
                visible: Bluetooth.defaultAdapter !== null
                width: panel.tileWidth
                icon: "\uf293"
                label: "Bluetooth"
                note: panel.state(on)
                on: Bluetooth.defaultAdapter?.enabled ?? false
                onClicked: Bluetooth.defaultAdapter.enabled = !on
            }

            // ---------- Settings Window ----------
            QuickTile {
                width: panel.tileWidth
                icon: "\uf013"
                label: "All settings"
                note: "Open window"
                onClicked: panel.settingsRequested()
            }
        }
    }
}
