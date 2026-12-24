// ScreenFrame.qml
// Thin frame around every monitor. It only draws and lets all clicks through;
// brightness, notifications and launcher keep their own hover strips on top of
// it. Width and corners are set in Theme.qml.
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
                mask: Region {}

                // Only the inner edge is round, the outer one is off the screen.
                Rectangle {
                    anchors {
                        fill: parent
                        margins: -Theme.frameRadius
                    }
                    radius: Theme.frameWidth + 2 * Theme.frameRadius
                    color: "transparent"
                    border.width: Theme.frameWidth + Theme.frameRadius
                    border.color: Theme.bg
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
