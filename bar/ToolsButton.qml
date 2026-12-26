// ToolsButton.qml
// Tools for screenshots, recordings and colors, in the panel below. While
// something is recorded it shows the time instead, a click then stops it.

import QtQuick
import qs
import qs.hypr
import qs.bar.popouts

BarButton {
    id: tools
    readonly property bool recording: ScreenCapture.recording

    text: recording ? "" : "\uf0ad"
    pixelSize: Theme.fontSizeBar + 2
    textWidth: recording ? pill.width : 18
    color: popouts?.open && popouts.source === tools ? Theme.accent : Theme.textDim
    details: recording ? null : panel
    onRecordingChanged: {
        if (recording && popouts?.source === tools)
            popouts.close();
    }
    onClicked: {
        if (recording)
            ScreenCapture.stop();
    }

    Component {
        id: panel

        ToolsPopout {
            onDone: tools.popouts.close()
        }
    }

    // ---------- Recording ----------
    BarPill {
        id: pill
        visible: tools.recording
        anchors.centerIn: parent
        width: row.width + 24
        color: Theme.surfaceHi

        Row {
            id: row
            anchors.centerIn: parent
            height: parent.height
            spacing: 8

            Rectangle {
                id: dot
                anchors.verticalCenter: parent.verticalCenter
                width: 9
                height: 9
                radius: Theme.corner(4.5)
                color: Theme.error
            }

            BarText {
                height: parent.height
                text: ScreenCapture.elapsed
                color: Theme.error
                renderType: Text.NativeRendering
                font.pixelSize: Theme.fontSizeNormal
            }

            BarText {
                height: parent.height
                text: "\uf04d"
                color: Theme.error
            }
        }
    }
}
