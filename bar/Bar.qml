// Bar.qml
// Status bar on every monitor, one piece from edge to edge:
//   left    name of the active program; launcher, open windows and tray slide
//           out next to it while the mouse is over it
//   center  workspaces with the dashboard
//   right   Claude usage, volume, network, VPN, Bluetooth, battery
// Each part has its own background. The workspaces and the items on the right
// open a panel while the mouse is over them.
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
    readonly property int sidePadding: 14
    readonly property int spacing: 16           // between different things
    signal launcherRequested()
    signal audioRequested()
    signal bluetoothRequested()
    signal pageRequested(string page)       // title of a settings page

    CurrentPlayer {
        id: currentPlayer
    }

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
                // The name stays where it is, the icons slide out behind it.
                BarGroup {
                    id: left
                    x: root.sidePadding
                    // A long name must not cover the workspaces.
                    maximumWidth: center.x - x - root.spacing

                    BarDrawer {
                        id: appDrawer
                        keepOpen: tray.menuOpen
                        head: ActiveWindow {
                            height: root.barHeight
                            screen: bar.modelData
                        }

                        // The buttons bring some distance of their own.
                        Item { width: 5; height: 1 }

                        BarButton {
                            height: root.barHeight
                            text: "\udb82\udcc7"
                            onClicked: root.launcherRequested()
                        }

                        Item { width: 5; height: 1 }

                        Taskbar {
                            id: taskbar
                            height: parent.height
                            screen: bar.modelData
                        }

                        // Line between windows and tray, only when there are both
                        Item {
                            visible: taskbar.width > 0 && tray.width > 0
                            width: 25
                            height: parent.height

                            Rectangle {
                                anchors.centerIn: parent
                                width: 1
                                height: 14
                                color: Theme.textMuted
                                opacity: 0.5
                            }
                        }

                        Tray {
                            id: tray
                            height: parent.height
                        }
                    }
                }

                // ---------- Center ----------
                // The workspaces stay exactly in the middle of the screen.
                BarGroup {
                    id: center
                    anchors.horizontalCenter: parent.horizontalCenter

                    Workspaces {
                        height: parent.height
                        screen: bar.modelData
                        popouts: detailsPanel
                        details: Component {
                            DashboardPopout {
                                player: currentPlayer.player
                                onCloseRequested: detailsPanel.close()
                                onPageRequested: page => {
                                    detailsPanel.close();
                                    root.pageRequested(page);
                                }
                            }
                        }
                    }
                }

                // ---------- Right ----------
                BarGroup {
                    id: right
                    anchors.right: parent.right
                    anchors.rightMargin: root.sidePadding
                    leftPadding: 5
                    rightPadding: 5

                    ClaudeButton {
                        height: parent.height
                        popouts: detailsPanel
                        onClicked: root.pageRequested("Claude")
                    }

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
