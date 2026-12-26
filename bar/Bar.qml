// Bar.qml
// Status bar on every monitor, one piece from edge to edge:
//   left    workspaces, tools for screenshots and recordings, name of the active
//           program; open windows and tray slide out next to it while the mouse
//           is over it
//   center  clock with the dashboard
//   right   load of processor, graphics card and memory, weather, Claude usage,
//           volume, network, VPN, Bluetooth, battery
// The clock, the tools and the items on the right open a panel while the mouse is over them.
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
import qs.settings.panels

Scope {
    id: root
    readonly property int barHeight: 42                  // same as in frame/ScreenFrame.qml
    readonly property int popoutSpace: 660      // room below the bar for the panel
    readonly property int sidePadding: 20
    readonly property int spacing: 16           // between different things
    // Names of the screens where a panel of the items on the right is open
    property var coveredScreens: []
    signal audioRequested()
    signal bluetoothRequested()
    signal pageRequested(string page)       // title of a settings page

    // ---------- Weather ----------
    // Shown all the time, so it is kept up to date while the bar is there. The
    // store only asks the service if its data is older than 15 minutes.
    Timer {
        interval: 5 * 60 * 1000
        running: Config.bar.enabled
        repeat: true
        triggeredOnStart: true
        onTriggered: WeatherStore.refresh(false)
    }

    // ---------- System Load ----------
    // Only measured while the bar is there
    LazyLoader {
        id: loadLoader
        active: Config.bar.enabled

        SystemLoad {}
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
            // Only while the mouse is over a panel that reacts to keys
            WlrLayershell.keyboardFocus: detailsPanel.wantsKeys
                ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            // ---------- Slide In and Out ----------
            // Hyprland's own layer animation is off for this namespace, see
            // ~/.config/hypr/rules/apps.lua.
            property bool shown: false
            Component.onCompleted: shown = Qt.binding(() => Config.bar.enabled)
            onShownChanged: detailsPanel.close()
            visible: Config.bar.enabled || slider.y > slider.hiddenY
            // The space is reserved by the frame, see frame/ScreenFrame.qml.
            exclusionMode: ExclusionMode.Ignore

            Item {
                id: slider
                width: parent.width
                height: root.barHeight
                // Hidden, its lower edge lies exactly on that of the frame. So line
                // and corners of both are never seen next to each other.
                readonly property int hiddenY: Theme.frameWidth - root.barHeight
                // The items are gone before the rest of the bar stops there.
                readonly property real contentOpacity: Math.max(0, 1 - 1.5 * y / hiddenY)
                y: bar.shown ? 0 : hiddenY

                Behavior on y {
                    NumberAnimation { duration: 220; easing.type: Easing.InOutCubic }
                }

                // ---------- Background ----------
                Rectangle {
                    anchors.fill: parent
                    color: Theme.bg
                }

                Rectangle {
                    x: Theme.frameWidth + Theme.frameRadius
                    y: parent.height - height
                    width: parent.width - 2 * x
                    height: Theme.borderWidth
                    color: Theme.border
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
                // The window stays next to the workspaces, the icons slide out
                // behind it.
                Item {
                    id: left
                    opacity: slider.contentOpacity
                    x: root.sidePadding
                    // A long name must not cover the clock.
                    width: Math.min(leftRow.implicitWidth, center.x - x - root.spacing)
                    height: parent.height
                    clip: true

                    Row {
                        id: leftRow
                        height: parent.height
                        spacing: root.spacing

                        Workspaces {
                            height: parent.height
                            screen: bar.modelData
                            popouts: detailsPanel
                        }

                        // Left of the drawer, so that it never moves.
                        ToolsButton {
                            height: parent.height
                            popouts: detailsPanel
                        }

                        BarDrawer {
                            id: appDrawer
                            keepOpen: tray.menuOpen || taskbar.menuOpen
                            head: ActiveWindow {
                                height: root.barHeight
                                screen: bar.modelData
                            }

                            Item { width: 14; height: 1 }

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
                }

                // ---------- Center ----------
                // The clock stays exactly in the middle of the screen.
                ClockGroup {
                    id: center
                    opacity: slider.contentOpacity
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: parent.height
                    popouts: detailsPanel
                    details: Component {
                        DashboardPopout {
                            onCloseRequested: detailsPanel.close()
                            onPageRequested: page => {
                                detailsPanel.close();
                                root.pageRequested(page);
                            }
                        }
                    }
                }

                // ---------- Right ----------
                Row {
                    id: right
                    opacity: slider.contentOpacity
                    anchors.right: parent.right
                    anchors.rightMargin: root.sidePadding - 6
                    height: parent.height

                    // Without the rings the weather gets a background, and Claude
                    // shares the one of the load.
                    BarGroup {
                        height: parent.height
                        backed: !Config.bar.rings

                        WeatherButton {
                            height: parent.height
                            popouts: detailsPanel
                            onSettingsRequested: {
                                detailsPanel.close();
                                root.pageRequested("Weather");
                            }
                        }
                    }

                    Item { width: Config.bar.rings ? 0 : 8; height: 1 }

                    BarGroup {
                        height: parent.height
                        skip: Config.bar.rings && claude.visible ? claude.width + gap.width : 0

                        ClaudeButton {
                            id: claude
                            height: parent.height
                            popouts: detailsPanel
                            onClicked: root.pageRequested("Claude")
                        }

                        Item {
                            id: gap
                            visible: Config.bar.rings && claude.visible
                            width: 8
                            height: 1
                        }

                        Repeater {
                            model: [
                                { kind: "cpu", icon: "\uf4bc" },
                                { kind: "gpu", icon: "\udb82\udcae" },
                                { kind: "memory", icon: "\uefc5" }
                            ]

                            LoadButton {
                                required property var modelData
                                // Without a known graphics card only two
                                visible: kind !== "gpu" || !!loadLoader.item?.stats.gpuFolder
                                height: root.barHeight
                                load: loadLoader.item
                                kind: modelData.kind
                                icon: modelData.icon
                                popouts: detailsPanel
                                onClicked: {
                                    detailsPanel.close();
                                    root.pageRequested("System Info");
                                }
                            }
                        }
                    }

                    Item { width: 8; height: 1 }

                    BarGroup {
                        height: parent.height

                        VolumeButton {
                            height: parent.height
                            popouts: detailsPanel
                            onSettingsRequested: root.audioRequested()
                        }

                        NetworkButton {
                            height: parent.height
                            popouts: detailsPanel
                            onSettingsRequested: root.pageRequested("Network")
                        }

                        VpnButton {
                            height: parent.height
                            popouts: detailsPanel
                        }

                        BluetoothButton {
                            height: parent.height
                            popouts: detailsPanel
                            onSettingsRequested: {
                                detailsPanel.close();
                                root.bluetoothRequested();
                            }
                        }

                        BatteryText {
                            height: parent.height
                            popouts: detailsPanel
                            onSettingsRequested: {
                                detailsPanel.close();
                                root.pageRequested("Battery");
                            }
                        }
                    }
                }

                // ---------- Details Panel ----------
                BarPopout {
                    id: detailsPanel
                    readonly property bool covering: open && detailsPanel.center > right.x
                    onCoveringChanged: {
                        const others = root.coveredScreens.filter(name => name !== bar.modelData.name);
                        root.coveredScreens = covering ? [...others, bar.modelData.name] : others;
                    }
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
