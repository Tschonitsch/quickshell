// ToolsPopout.qml
// One row of tools: photo or video, then what to take. The color picker is only
// there when hyprpicker is installed.

// ---------- Imports ----------
import QtQuick
import qs
import qs.hypr
import qs.settings.controls
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: page
    signal done()       // a tool was chosen

    // As wide as the preview of a workspace, with the tools in the middle.
    implicitWidth: Math.max(Theme.leftPanelWidth, row.implicitWidth)
    implicitHeight: row.implicitHeight
    // ---------- Properties ----------
    // ---------- On Completed ----------
    Component.onCompleted: ScreenCapture.lookForPicker()
    // ---------- On Completed ----------

    // ---------- Row ----------
    Row {
        id: row
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6

        HoverGlide {}

        // ---------- Photo or Video ----------
        ToolButton {
            icon: "\uf030"
            label: "Photo"
            selected: !ScreenCapture.video || ScreenCapture.recording
            onClicked: ScreenCapture.video = false
        }

        // Only one recording at a time
        ToolButton {
            enabled: !ScreenCapture.recording
            opacity: enabled ? 1 : 0.4
            icon: "\uf03d"
            label: "Video"
            selected: ScreenCapture.video && !ScreenCapture.recording
            onClicked: ScreenCapture.video = true
        }

        Divider {}
        // ---------- Photo or Video ----------

        // ---------- What ----------
        Repeater {
            model: [
                { mode: "region", icon: "\uf125" },
                { mode: "window", icon: "\uf2d0" },
                { mode: "fullscreen", icon: "\uf108" }
            ]

            ToolButton {
                required property var modelData
                icon: modelData.icon
                onClicked: {
                    page.done();
                    ScreenCapture.take(modelData.mode);
                }
            }
        }
        // ---------- What ----------

        // ---------- Color ----------
        Divider {
            visible: ScreenCapture.canPick
        }

        ToolButton {
            visible: ScreenCapture.canPick
            icon: "\uf1fb"
            onClicked: {
                page.done();
                ScreenCapture.pick();
            }
        }
        // ---------- Color ----------
    }
    // ---------- Row ----------

    // ---------- Divider ----------
    // Not enabled, so the light under the mouse skips it.
    component Divider: Item {
        enabled: false
        width: 9
        height: 36

        Rectangle {
            anchors.centerIn: parent
            width: 1
            height: 18
            color: Theme.border
        }
    }
    // ---------- Divider ----------
}
