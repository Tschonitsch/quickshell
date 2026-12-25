// QuickPanel.qml
// Content of the quick menu, from top to bottom: time and weather, switches,
// sliders, media player, load of the computer and the notifications, which get
// the remaining height. Add a setting: another QuickTile in the grid.

import QtQuick
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import qs
import qs.bar
import qs.bar.popouts
import qs.config
import qs.hypr
import qs.quick
import qs.settings.controls
import qs.wallpaper

Item {
    id: panel
    signal settingsRequested()
    signal pageRequested(string page)     // title of a settings page
    signal wallpaperRequested()
    signal closeRequested()
    property string screenName

    readonly property int padding: 16
    readonly property int gap: 10
    readonly property real tileWidth: (width - 2 * padding - gap) / 2
    // Too low for everything, e.g. on a small laptop
    readonly property bool compact: height < 900
    implicitWidth: 420

    function state(on) {
        return on ? "On" : "Off";
    }

    // ---------- Microphone ----------
    readonly property var source: Pipewire.defaultAudioSource

    // The state is only known for tracked nodes.
    PwObjectTracker {
        objects: panel.source ? [panel.source] : []
    }

    // ---------- Fixed Part ----------
    Column {
        id: content
        x: panel.padding
        y: panel.padding
        width: parent.width - 2 * panel.padding
        spacing: 14

        QuickHeader {
            width: parent.width
            onPageRequested: page => panel.pageRequested(page)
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

            // ---------- Microphone ----------
            QuickTile {
                visible: panel.source !== null
                width: panel.tileWidth
                icon: on ? "\uf130" : "\uf131"
                label: "Microphone"
                note: on ? "On" : "Muted"
                on: !(panel.source?.audio?.muted ?? true)
                enabled: !!panel.source?.audio
                onClicked: panel.source.audio.muted = on
            }

            // ---------- Wallpaper ----------
            QuickTile {
                width: panel.tileWidth
                icon: "\uf03e"
                label: "Wallpaper"
                note: "Open switcher"
                onClicked: panel.wallpaperRequested()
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

        // ---------- Sliders ----------
        QuickSliders {
            width: parent.width
            screenName: panel.screenName
        }

        // ---------- Media ----------
        CurrentPlayer {
            id: current
        }

        QuickMedia {
            visible: current.player !== null
            width: parent.width
            player: current.player
            onClicked: {
                PlayerWindow.open(current.player);
                panel.closeRequested();
            }
        }

        // ---------- System ----------
        QuickSystem {
            visible: !panel.compact
            width: parent.width
            onClicked: panel.pageRequested("System Info")
        }
    }

    // ---------- Notifications ----------
    QuickNotifications {
        anchors {
            top: content.bottom
            topMargin: content.spacing
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            margins: panel.padding
        }
    }
}
