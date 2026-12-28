// Bar.qml
// Status bar on every monitor, one piece from edge to edge:
//   left    workspaces and tools for screenshots and recordings, name of the
//           active program with the list of open windows and the tray below
//   center  clock with the dashboard and what uses microphone, camera or screen
//   right   load of processor, graphics card and memory, weather, Claude usage,
//           volume, network, VPN, Bluetooth, phone, battery
// Workspaces, tools, program name, clock and the items on the right open a panel
// while the mouse is over them.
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
    readonly property int popoutSpace: 800      // room below the bar for the panel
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
    // Bar and frame are on the same layer, where the window opened last lies on
    // top. So a bar waits until the frame of its monitor is there.
    property var barScreens: []

    Timer {
        id: raise
        interval: 150
        running: true
        onTriggered: root.barScreens = Screens.shown
    }

    Connections {
        target: Screens
        function onShownChanged() {
            root.barScreens = root.barScreens.filter(screen => Screens.shown.includes(screen));
            raise.restart();
        }
    }

    Variants {
        model: root.barScreens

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
                    x: Theme.frameWidth + detailsPanel.leftCorner
                    y: parent.height - height
                    width: parent.width - x - Theme.frameWidth - detailsPanel.rightCorner
                    height: Theme.borderWidth
                    color: Theme.border
                }

                // Smaller while a panel is close to them
                BarFillet {
                    visible: size > 0
                    x: Theme.frameWidth
                    y: parent.height
                    size: detailsPanel.leftCorner
                }

                BarFillet {
                    visible: size > 0
                    x: parent.width - Theme.frameWidth
                    y: parent.height
                    onLeft: false
                    size: detailsPanel.rightCorner
                }

                // ---------- Left ----------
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

                        // Workspaces and tools share one background. Left of
                        // the name, so that the tools never move.
                        BarGroup {
                            height: parent.height

                            Item { width: 6; height: 1 }

                            Workspaces {
                                height: parent.height
                                screen: bar.modelData
                                popouts: detailsPanel
                            }

                            Item {
                                width: 9
                                height: parent.height

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 1
                                    height: 16
                                    color: Theme.textMuted
                                    opacity: 0.5
                                }
                            }

                            ToolsButton {
                                height: parent.height
                                popouts: detailsPanel
                            }

                            Item { width: 4; height: 1 }
                        }

                        ActiveWindow {
                            height: parent.height
                            screen: bar.modelData
                            popouts: detailsPanel
                        }
                    }
                }

                // ---------- Center ----------
                // The clock stays exactly in the middle of the screen.
                ClockGroup {
                    id: center
                    opacity: slider.contentOpacity
                    x: Math.round(parent.width / 2 - panelCenter)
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

                    // The weather has its own background, Claude shares the one of
                    // the load.
                    BarGroup {
                        height: parent.height
                        WeatherButton {
                            height: parent.height
                            popouts: detailsPanel
                            onSettingsRequested: {
                                detailsPanel.close();
                                root.pageRequested("Weather");
                            }
                        }
                    }

                    Item { width: 8; height: 1 }

                    BarGroup {
                        height: parent.height
                        ClaudeButton {
                            id: claude
                            height: parent.height
                            popouts: detailsPanel
                            onClicked: root.pageRequested("Claude")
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

                        PhoneButton {
                            height: parent.height
                            popouts: detailsPanel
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
