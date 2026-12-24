// Bar.qml
// Status bar on every monitor, one piece from edge to edge:
//   left    launcher with the tray as a drawer, open windows
//   center  time, workspaces with the dashboard, music
//   right   volume, network, VPN, Bluetooth, battery
// The items stand directly on the bar, only space separates them. Music and the
// items on the right show details in a panel while the mouse is over them.
//
//   qs ipc call bar toggle | open | close

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.config
import qs.bar
import qs.bar.popouts

Scope {
    id: root
    readonly property int barHeight: 42                  // same as in frame/ScreenFrame.qml
    readonly property int popoutSpace: 460      // room below the bar for the panel
    readonly property int sidePadding: 20
    readonly property int spacing: 16           // between different things
    signal launcherRequested()
    signal audioRequested()
    signal bluetoothRequested()
    signal clockRequested()

    // ---------- One Bar per Monitor ----------
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar
            required property var modelData
            screen: modelData
            anchors {
                top: true
                left: true
                right: true
            }
            // The window is higher than the bar, but only the bar and an open
            // panel take clicks.
            implicitHeight: root.barHeight + root.popoutSpace
            mask: Region {
                item: slider
                Region { item: detailsPanel.area }
            }
            color: "transparent"
            WlrLayershell.namespace: "quickshell-bar"
            WlrLayershell.layer: WlrLayer.Top

            // ---------- Slide In and Out ----------
            // Hyprland's own layer animation is off for this namespace, see
            // ~/.config/hypr/rules/quickshell/quickshell.lua.
            property bool shown: false
            Component.onCompleted: shown = Qt.binding(() => Config.bar.enabled)
            onShownChanged: detailsPanel.close()
            visible: Config.bar.enabled || slider.y > -root.barHeight
            // The space is reserved by the frame, see frame/ScreenFrame.qml.
            exclusionMode: ExclusionMode.Ignore

            Item {
                id: slider
                width: parent.width
                height: root.barHeight
                y: bar.shown ? 0 : -root.barHeight

                Behavior on y {
                    NumberAnimation { duration: 220; easing.type: Easing.InOutCubic }
                }

                // ---------- Background ----------
                Rectangle {
                    anchors.fill: parent
                    color: Theme.bg
                }

                BarFillet {
                    x: Theme.frameWidth
                    y: parent.height
                }

                BarFillet {
                    x: parent.width - Theme.frameWidth
                    y: parent.height
                    onLeft: false
                }

                // ---------- Left ----------
                Row {
                    id: left
                    x: root.sidePadding
                    // Many open windows must not cover the clock.
                    width: Math.min(implicitWidth, clock.x - x - root.spacing)
                    height: parent.height
                    spacing: root.spacing
                    clip: true

                    // The tray slides out while the mouse is over the launcher.
                    BarDrawer {
                        id: trayDrawer
                        keepOpen: tray.menuOpen
                        head: BarButton {
                            height: root.barHeight
                            text: "\udb82\udcc7"
                            onClicked: root.launcherRequested()
                        }

                        Item { width: 8; height: 1 }

                        Tray {
                            id: tray
                            height: parent.height
                        }

                        Item { width: 8; height: 1 }
                    }

                    Taskbar {
                        height: parent.height
                        screen: bar.modelData
                    }
                }

                // ---------- Center ----------
                // The workspaces stay exactly in the middle of the screen.
                Workspaces {
                    id: workspaces
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: parent.height
                    screen: bar.modelData
                    popouts: detailsPanel
                    details: Component {
                        DashboardPopout { player: media.player }
                    }
                }

                ClockGroup {
                    id: clock
                    anchors.right: workspaces.left
                    anchors.rightMargin: root.spacing
                    height: parent.height
                    onClockRequested: root.clockRequested()
                }

                MediaButton {
                    id: media
                    anchors.left: workspaces.right
                    anchors.leftMargin: root.spacing
                    height: parent.height
                    popouts: detailsPanel
                }

                // ---------- Right ----------
                Row {
                    id: right
                    anchors.right: parent.right
                    anchors.rightMargin: root.sidePadding - 9
                    height: parent.height

                    VolumeButton {
                        height: parent.height
                        popouts: detailsPanel
                        onSettingsRequested: root.audioRequested()
                    }

                    NetworkButton {
                        height: parent.height
                        popouts: detailsPanel
                    }

                    VpnButton {
                        height: parent.height
                        popouts: detailsPanel
                    }

                    BluetoothButton {
                        height: parent.height
                        popouts: detailsPanel
                        onSettingsRequested: root.bluetoothRequested()
                    }

                    BatteryText {
                        height: parent.height
                        popouts: detailsPanel
                    }
                }

                // ---------- Details Panel ----------
                BarPopout {
                    id: detailsPanel
                    y: parent.height
                    width: parent.width
                }
            }
        }
    }

    // ---------- IPC ----------
    IpcHandler {
        target: "bar"

        function toggle(): void {
            Config.bar.enabled = !Config.bar.enabled;
        }

        function open(): void {
            Config.bar.enabled = true;
        }

        function close(): void {
            Config.bar.enabled = false;
        }
    }
}
