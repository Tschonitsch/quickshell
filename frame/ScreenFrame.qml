// ScreenFrame.qml
// Thin frame around every monitor. It also holds the strips at the edges that
// open a menu when the mouse rests there; everywhere else it lets all clicks
// through. Width and corners are set in Theme.qml. A monitor without the shell,
// see config/Screens.qml, keeps the frame but has no bar and no strips.
//
// The bar is a window of its own in the same color, so both look like one shape
// and the frame stays when the bar is hidden.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.config
import qs.frame
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: root
    property int barHeight: 42
    signal launcherRequested(var screen)
    signal quickRequested(var screen)
    signal notificationsRequested(var screen)
    // ---------- Properties ----------

    // ---------- Monitor ----------
    Variants {
        // ---------- Properties ----------
        model: Quickshell.screens
        // ---------- Properties ----------

        // ---------- Monitor ----------
        Scope {
            // ---------- Properties ----------
            id: monitor
            required property var modelData
            readonly property bool full: Screens.has(modelData.name)
            // ---------- Properties ----------

            // ---------- Frame ----------
            PanelWindow {
                // ---------- Properties ----------
                id: frame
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
                mask: monitor.full ? strips : nothing
                // ---------- Properties ----------

                // ---------- Strips ----------
                Region {
                    id: strips
                    item: bottomEdge
                    Region { item: leftEdge }
                    Region { item: rightEdge }
                }
                // ---------- Strips ----------

                // ---------- Properties ----------
                Region { id: nothing }
                // ---------- Properties ----------

                // ---------- Inner Edge ----------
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
                // ---------- Inner Edge ----------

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
                // ---------- Line ----------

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

                // Both sides: as high as the menus that open there. Wider than the
                // frame, because the mouse does not stop where another monitor is
                // next to it. The gap beside the windows is free.
                readonly property int sideTop:
                    (Config.bar.enabled ? root.barHeight : Theme.frameWidth) + Theme.frameRadius
                readonly property int sideWidth: Theme.frameWidth + 10
                readonly property int sideHeight:
                    height - sideTop - Theme.frameWidth - Theme.frameRadius

                EdgeTrigger {
                    id: leftEdge
                    anchors.left: parent.left
                    y: frame.sideTop
                    width: frame.sideWidth
                    height: frame.sideHeight
                    onTriggered: root.quickRequested(monitor.modelData)
                }

                EdgeTrigger {
                    id: rightEdge
                    anchors.right: parent.right
                    y: frame.sideTop
                    width: frame.sideWidth
                    height: frame.sideHeight
                    onTriggered: root.notificationsRequested(monitor.modelData)
                }
                // ---------- Hover Strips ----------
            }
            // ---------- Frame ----------

            // ---------- Reserved Space ----------
            FrameSpace {
                screen: monitor.modelData
                anchors.top: true
                exclusiveZone: Config.bar.enabled && monitor.full ? root.barHeight : Theme.frameWidth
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
            // ---------- Reserved Space ----------
        }
        // ---------- Monitor ----------
    }
    // ---------- Monitor ----------
}
