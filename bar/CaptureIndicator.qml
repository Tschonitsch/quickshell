// CaptureIndicator.qml
// Red icons while microphone, camera or screen are in use, shown left of the
// time. While the shell records it also shows the time, a click then stops the
// recording.

// ---------- Imports ----------
import QtQuick
import qs
import qs.hypr
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: indicator
    readonly property bool recording: ScreenCapture.recording

    implicitWidth: row.width
    // ---------- Properties ----------

    // ---------- Device Icons ----------
    Row {
        id: row
        height: parent.height
        spacing: 10
        opacity: mouse.containsMouse ? 0.75 : 1

        Icon {
            visible: DeviceUse.microphone
            text: "\uf130"
        }

        Icon {
            visible: DeviceUse.camera
            text: "\uf03d"
        }

        Icon {
            visible: DeviceUse.screen
            text: "\uf108"
        }

        BarText {
            visible: indicator.recording
            height: parent.height
            text: ScreenCapture.elapsed
            color: Theme.error
            renderType: Text.NativeRendering
            font.pixelSize: Theme.fontSizeNormal
        }

        Icon {
            visible: indicator.recording
            text: "\uf04d"
        }
    }
    // ---------- Device Icons ----------

    // ---------- Mouse ----------
    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: indicator.recording
        hoverEnabled: true
        cursorShape: indicator.recording ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: ScreenCapture.stop()
    }
    // ---------- Mouse ----------

    // ---------- Icon ----------
    component Icon: BarText {
        height: parent.height
        color: Theme.error
        font.pixelSize: Theme.fontSizeBar + 3
    }
    // ---------- Icon ----------
}
