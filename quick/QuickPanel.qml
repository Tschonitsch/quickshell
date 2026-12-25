// QuickPanel.qml
// Content of the quick menu, from top to bottom: time and weather, switches,
// sliders, media player, calendar, clipboard, which gets the remaining height,
// and the power buttons. Add a setting: another QuickTile in the grid.

import QtQuick
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import qs
import qs.bar
import qs.bar.popouts
import qs.config
import qs.hypr
import qs.notifications
import qs.quick
import qs.settings.controls
import qs.settings.panels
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
    readonly property real tileWidth: (width - 2 * padding - 2 * gap) / 3
    // Too low for everything, e.g. on a small laptop
    readonly property bool compact: height < 1150
    implicitWidth: 420

    // ---------- Microphone ----------
    readonly property var source: Pipewire.defaultAudioSource

    // The state is only known for tracked nodes.
    PwObjectTracker {
        objects: panel.source ? [panel.source] : []
    }

    // ---------- Content ----------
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
            columns: 3
            spacing: panel.gap

            // ---------- Game Mode ----------
            QuickTile {
                width: panel.tileWidth
                icon: "\uf11b"
                label: GameMode.error !== "" ? "Failed" : "Game mode"
                on: GameMode.active
                enabled: !GameMode.busy
                onClicked: GameMode.toggle()
            }

            // ---------- Do Not Disturb ----------
            QuickTile {
                width: panel.tileWidth
                icon: on ? "\uf1f6" : "\uf0f3"
                label: "Do not disturb"
                on: Config.notifications.doNotDisturb
                onClicked: NotificationService.toggleDnd()
            }

            // ---------- Dark Mode ----------
            QuickTile {
                width: panel.tileWidth
                icon: on ? "\uf186" : "\uf185"
                label: "Dark mode"
                on: Appearance.mode === "dark"
                onClicked: Appearance.setMode(on ? "light" : "dark")
            }

            // ---------- Status Bar ----------
            QuickTile {
                width: panel.tileWidth
                icon: "\uf2d0"
                label: "Status bar"
                on: Config.bar.enabled
                onClicked: Config.bar.enabled = !on
            }

            // ---------- Wi-Fi ----------
            QuickTile {
                visible: Networking.devices.values.some(device => device.type === DeviceType.Wifi)
                width: panel.tileWidth
                icon: "\uf1eb"
                label: "Wi-Fi"
                on: Networking.wifiEnabled
                enabled: Networking.wifiHardwareEnabled
                onClicked: Networking.wifiEnabled = !on
            }

            // ---------- Bluetooth ----------
            QuickTile {
                visible: Bluetooth.defaultAdapter !== null
                width: panel.tileWidth
                icon: "\uf293"
                label: "Bluetooth"
                on: Bluetooth.defaultAdapter?.enabled ?? false
                onClicked: Bluetooth.defaultAdapter.enabled = !on
            }

            // ---------- Microphone ----------
            QuickTile {
                visible: panel.source !== null
                width: panel.tileWidth
                icon: on ? "\uf130" : "\uf131"
                label: "Microphone"
                on: !(panel.source?.audio?.muted ?? true)
                enabled: !!panel.source?.audio
                onClicked: panel.source.audio.muted = on
            }

            // ---------- Wallpaper ----------
            QuickTile {
                width: panel.tileWidth
                icon: "\uf03e"
                label: "Wallpaper"
                onClicked: panel.wallpaperRequested()
            }

            // ---------- Settings Window ----------
            QuickTile {
                width: panel.tileWidth
                icon: "\uf013"
                label: "Settings"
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

        // ---------- Calendar ----------
        MonthCalendar {
            visible: !panel.compact
            width: parent.width
            wheel: true
            onDayClicked: panel.pageRequested("Calendar")
        }
    }

    // ---------- Clipboard ----------
    QuickClipboard {
        visible: height >= 110
        anchors {
            top: content.bottom
            topMargin: content.spacing
            bottom: power.top
            bottomMargin: content.spacing
            left: content.left
            right: content.right
        }
        onCopied: panel.closeRequested()
    }

    // ---------- Power ----------
    QuickPower {
        id: power
        anchors {
            left: content.left
            right: content.right
            bottom: parent.bottom
            bottomMargin: panel.padding
        }
        onCloseRequested: panel.closeRequested()
    }
}
