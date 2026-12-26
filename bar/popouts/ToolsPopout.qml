// ToolsPopout.qml
// One row of tools: photo or video, then what to take. The color picker is only
// there when hyprpicker is installed.

import QtQuick
import qs
import qs.hypr
import qs.settings.controls

Row {
    id: page
    signal done()       // a tool was chosen

    spacing: 6
    Component.onCompleted: ScreenCapture.lookForPicker()

    HoverGlide {}

    // ---------- Photo or Video ----------
    ToolButton {
        icon: "\uf030"
        label: "Photo"
        selected: !ScreenCapture.video
        onClicked: ScreenCapture.video = false
    }

    ToolButton {
        icon: "\uf03d"
        label: "Video"
        selected: ScreenCapture.video
        onClicked: ScreenCapture.video = true
    }

    Divider {}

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
}
