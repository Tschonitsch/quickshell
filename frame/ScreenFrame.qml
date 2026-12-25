// ScreenFrame.qml
// Thin frame around every monitor. It also holds the strips at the edges that
// open a menu when the mouse rests there; everywhere else it lets all clicks
// through. Width and corners are set in Theme.qml.
//
// The bar is a window of its own in the same color, so both look like one shape
// and the frame stays when the bar is hidden.

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.config
import qs.frame

Scope {
    id: root
    property int barHeight: 42
    signal launcherRequested(var screen)
    signal quickRequested(var screen)
    signal brightnessRequested(var screen)
    signal notificationsRequested(var screen)

    Variants {
        model: Quickshell.screens

        Scope {
            id: monitor
            required property var modelData

            // ---------- Frame ----------
            PanelWindow {
                screen: monitor.modelData
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "quickshell-frame"
                WlrLayershell.layer: WlrLayer.Top
                mask: Region {
                    item: bottomEdge
                    Region { item: leftEdge }
                    Region { item: rightEdge }
                    Region { item: cornerEdge }
                }

                // Only the inner edge is round, the outer one is off the screen.
                Rectangle {
                    readonly property int outside: 20
                    anchors {
                        fill: parent
                        margins: -outside
                    }
                    radius: border.width + Theme.frameRadius
                    color: "transparent"
                    border.width: Theme.frameWidth + outside
                    border.color: Theme.bg
                }

                // ---------- Line ----------
                // On the frame itself, so the bar and the menus cover it where
                // they grow out of the frame. They continue it around them.
                Rectangle {
                    anchors {
                        fill: parent
                        margins: Theme.frameWidth - Theme.borderWidth
                    }
                    radius: Theme.frameRadius > 0 ? Theme.frameRadius + Theme.borderWidth : 0
                    color: "transparent"
                    border.width: Theme.borderWidth
                    border.color: Theme.border
                }

                // ---------- Hover Strips ----------
                EdgeTrigger {
                    id: bottomEdge
                    anchors {
                        bottom: parent.bottom
                        horizontalCenter: parent.horizontalCenter
                    }
                    width: 500
                    height: Theme.frameWidth
                    onTriggered: root.launcherRequested(monitor.modelData)
                }

                // Wider than the frame, because the mouse does not stop here when
                // another monitor is on the left. The gap next to it is free.
                EdgeTrigger {
                    id: leftEdge
                    anchors {
                        left: parent.left
                        verticalCenter: parent.verticalCenter
                    }
                    width: Theme.frameWidth + 10
                    height: 500
                    onTriggered: root.quickRequested(monitor.modelData)
                }

                EdgeTrigger {
                    id: rightEdge
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }
                    width: Theme.frameWidth
                    height: 484
                    onTriggered: root.brightnessRequested(monitor.modelData)
                }

                // Below the bar and its curve
                EdgeTrigger {
                    id: cornerEdge
                    anchors.right: parent.right
                    y: root.barHeight + Theme.frameRadius
                    width: Theme.frameWidth
                    height: 300
                    onTriggered: root.notificationsRequested(monitor.modelData)
                }
            }

            // ---------- Reserved Space ----------
            FrameSpace {
                screen: monitor.modelData
                anchors.top: true
                exclusiveZone: Config.bar.enabled ? root.barHeight : Theme.frameWidth
            }

            FrameSpace {
                screen: monitor.modelData
                anchors.bottom: true
            }

            FrameSpace {
                screen: monitor.modelData
                anchors.left: true
            }

            FrameSpace {
                screen: monitor.modelData
                anchors.right: true
            }
        }
    }
}
