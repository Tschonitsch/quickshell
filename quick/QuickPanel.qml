// QuickPanel.qml
// Content of the quick menu in two tabs. The first has time and weather,
// switches, sliders, the media player, which gets the remaining height, and the
// power buttons, the second the week
// with weather, appointments and notes, see QuickPlanner.qml. Space plays and
// pauses the media player of the first tab.
// Add a tile: another QuickTile with a name in QuickTiles.
// It appears once added with the plus, or listed in Config.bar.quickTiles.

import QtQuick
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import qs
import qs.settings.controls
import qs.bar
import qs.bar.popouts
import qs.config
import qs.hypr
import qs.notifications
import qs.quick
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
    readonly property real tileWidth: Math.floor((width - 2 * padding - 2 * gap) / 3)     // whole, so three fit
    implicitWidth: 420

    // ---------- Microphone and Sound ----------
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var sink: Pipewire.defaultAudioSink

    // The state is only known for tracked nodes.
    PwObjectTracker {
        objects: [panel.source, panel.sink].filter(node => !!node)
    }

    // ---------- Tabs ----------
    readonly property var tabs: ["Controls", "Planner"]
    // Saved, so it opens where it was left. Unknown names show the first one.
    readonly property int tab: Math.max(0, tabs.indexOf(Config.bar.quickTab))
    property bool animated: false       // not while the panel is being built

    TabBar {
        id: tabBar
        x: panel.padding
        y: panel.padding
        width: parent.width - 2 * panel.padding
        tabs: panel.tabs
        icons: ["\uf1de", "\uf073"]     // sliders, calendar
        tab: panel.tab
        animated: panel.animated
        onSelected: name => {
            panel.animated = true;
            Config.bar.quickTab = name;
        }
    }

    // Only the visible tab exists, so lyrics are not searched for the other.
    Loader {
        id: page
        anchors {
            top: tabBar.bottom
            topMargin: 14
            bottom: parent.bottom
            bottomMargin: panel.padding
            left: tabBar.left
            right: tabBar.right
        }
        sourceComponent: panel.tab === 0 ? controls : planner
        transform: Translate { id: slide }
        onLoaded: {
            if (panel.animated)
                appear.restart();
        }
    }

    // The new page comes from the side of its tab.
    ParallelAnimation {
        id: appear
        NumberAnimation { target: page; property: "opacity"; from: 0; to: 1; duration: 200 }
        NumberAnimation {
            target: slide
            property: "x"
            from: panel.tab === 0 ? -24 : 24
            to: 0
            duration: 260
            easing.type: Easing.OutCubic
        }
    }

    Component {
        id: planner
        QuickPlanner {
            onDashboardRequested: panel.pageRequested("Dashboard")
        }
    }

    // ---------- Controls ----------
    Component {
        id: controls

        Item {
            Column {
                id: content
                width: parent.width
                spacing: 14

                QuickHeader {
                    width: parent.width
                    onPageRequested: page => panel.pageRequested(page)
                    editing: tiles.editing
                    onEditClicked: tiles.editing = !tiles.editing
                    adding: tiles.adding
                    onAddClicked: tiles.adding = !tiles.adding
                }

                QuickTiles {
                    id: tiles
                    width: parent.width
                    tileWidth: panel.tileWidth
                    gap: panel.gap

                    // ---------- Game Mode ----------
                    QuickTile {
                        name: "gameMode"
                        icon: "\uf11b"
                        label: GameMode.error !== "" ? "Failed" : "Game mode"
                        on: GameMode.active
                        enabled: !GameMode.busy
                        onClicked: GameMode.toggle()
                    }

                    // ---------- Do Not Disturb ----------
                    QuickTile {
                        name: "doNotDisturb"
                        icon: on ? "\uf1f6" : "\uf0f3"
                        label: "Do not disturb"
                        on: Config.notifications.doNotDisturb
                        onClicked: NotificationService.toggleDnd()
                    }

                    // ---------- Dark Mode ----------
                    QuickTile {
                        name: "darkMode"
                        icon: on ? "\uf186" : "\uf185"
                        label: "Dark mode"
                        on: Appearance.mode === "dark"
                        onClicked: Appearance.setMode(on ? "light" : "dark")
                    }

                    // ---------- Status Bar ----------
                    QuickTile {
                        name: "statusBar"
                        icon: "\uf2d0"
                        label: "Status bar"
                        on: Config.bar.enabled
                        onClicked: Config.bar.enabled = !on
                    }

                    // ---------- Wi-Fi ----------
                    QuickTile {
                        name: "wifi"
                        available: Networking.devices.values.some(device => device.type === DeviceType.Wifi)
                        icon: "\uf1eb"
                        label: "Wi-Fi"
                        on: Networking.wifiEnabled
                        enabled: Networking.wifiHardwareEnabled
                        onClicked: Networking.wifiEnabled = !on
                    }

                    // ---------- Bluetooth ----------
                    QuickTile {
                        name: "bluetooth"
                        available: Bluetooth.defaultAdapter !== null
                        icon: "\uf293"
                        label: "Bluetooth"
                        on: Bluetooth.defaultAdapter?.enabled ?? false
                        onClicked: Bluetooth.defaultAdapter.enabled = !on
                    }

                    // ---------- Microphone ----------
                    QuickTile {
                        name: "microphone"
                        available: panel.source !== null
                        icon: on ? "\uf130" : "\uf131"
                        label: "Microphone"
                        on: !(panel.source?.audio?.muted ?? true)
                        enabled: !!panel.source?.audio
                        onClicked: panel.source.audio.muted = on
                    }

                    // ---------- Wallpaper ----------
                    QuickTile {
                        name: "wallpaper"
                        icon: "\uf03e"
                        label: "Wallpaper"
                        onClicked: panel.wallpaperRequested()
                    }

                    // ---------- Settings Window ----------
                    QuickTile {
                        name: "settings"
                        icon: "\uf013"
                        label: "Settings"
                        onClicked: panel.settingsRequested()
                    }

                    // ---------- Night Light ----------
                    QuickTile {
                        name: "nightLight"
                        icon: "\uf0eb"
                        label: NightLight.error !== "" ? "Night light failed" : "Night light"
                        on: NightLight.active
                        onClicked: NightLight.toggle()
                    }

                    // Not there until added with the plus.
                    // ---------- Screenshot ----------
                    QuickTile {
                        name: "screenshot"
                        icon: "\uf030"
                        label: "Screenshot"
                        onClicked: {
                            panel.closeRequested();
                            const video = ScreenCapture.video;
                            ScreenCapture.video = false;
                            ScreenCapture.take("region");
                            ScreenCapture.video = video;
                        }
                    }

                    // ---------- Recording ----------
                    QuickTile {
                        name: "record"
                        icon: on ? "\uf04d" : "\uf03d"
                        label: on ? "Stop " + ScreenCapture.elapsed : "Record"
                        on: ScreenCapture.recording
                        onClicked: {
                            panel.closeRequested();
                            if (on) {
                                ScreenCapture.stop();
                                return;
                            }
                            const video = ScreenCapture.video;
                            ScreenCapture.video = true;
                            ScreenCapture.take("region");
                            ScreenCapture.video = video;
                        }
                    }

                    // ---------- Color Picker ----------
                    QuickTile {
                        name: "colorPicker"
                        available: ScreenCapture.canPick
                        icon: "\uf1fb"
                        label: "Color picker"
                        onClicked: {
                            panel.closeRequested();
                            ScreenCapture.pick();
                        }
                    }

                    // ---------- Sound ----------
                    QuickTile {
                        name: "sound"
                        available: panel.sink !== null
                        icon: on ? "\uf028" : "\uf026"
                        label: "Sound"
                        on: !(panel.sink?.audio?.muted ?? true)
                        enabled: !!panel.sink?.audio
                        onClicked: panel.sink.audio.muted = on
                    }
                }

                // ---------- Adding Tiles ----------
                Column {
                    visible: tiles.adding
                    width: parent.width
                    spacing: panel.gap

                    SettingsText {
                        x: 4
                        text: tiles.others.length > 0 ? "Click to add" : "All tiles are there"
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    Flow {
                        width: parent.width
                        spacing: panel.gap

                        Repeater {
                            model: tiles.others

                            QuickTile {
                                required property var modelData
                                width: panel.tileWidth
                                icon: modelData.icon
                                label: modelData.label
                                onClicked: tiles.add(modelData.name)
                            }
                        }
                    }
                }

                // ---------- Sliders ----------
                QuickSliders {
                    visible: !tiles.adding
                    width: parent.width
                    screenName: panel.screenName
                }
            }

            // ---------- Media ----------
            CurrentPlayer {
                id: current
            }

            // Only on this tab, as it is gone with it.
            Shortcut {
                sequence: "Space"
                autoRepeat: false
                onActivated: {
                    if (current.player?.canTogglePlaying)
                        current.player.togglePlaying();
                }
            }

            QuickMedia {
                visible: !tiles.adding      // the offered tiles need the room
                anchors {
                    top: content.bottom
                    topMargin: content.spacing
                    bottom: power.top
                    bottomMargin: content.spacing
                }
                width: parent.width
                player: current.player
                players: current.players
                onClicked: {
                    PlayerWindow.open(current.player);
                    panel.closeRequested();
                }
            }

            // ---------- Power ----------
            QuickPower {
                id: power
                anchors {
                    left: content.left
                    right: content.right
                    bottom: parent.bottom
                }
                onCloseRequested: panel.closeRequested()
            }
        }
    }
}
