// AudioVolume.qml
// Volume slider and mute button of a PipeWire node (device or app).

// ---------- Imports ----------
import QtQuick
import qs
import qs.settings.controls
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: control
    required property var node          // PwNode, has to be tracked

    readonly property bool isOutput: node.isSink
    readonly property bool muted: node.audio?.muted ?? false
    readonly property int percent: Math.round((node.audio?.volume ?? 0) * 100)

    implicitWidth: 300
    implicitHeight: volume.height
    height: implicitHeight
    // ---------- Properties ----------

    // ---------- Icon ----------
    function icon(silent) {
        if (!isOutput)
            return silent ? "\uf131" : "\uf130";
        if (silent)
            return "\udb81\udf5f";
        return percent === 0 ? "\uf026" : percent < 50 ? "\uf027" : "\uf028";
    }
    // ---------- Icon ----------

    // ---------- Volume ----------
    SettingsSlider {
        id: volume
        width: parent.width - muteButton.width - 12
        opacity: control.muted ? 0.45 : 1
        // Volumes above 100 % are possible elsewhere, but not on this slider.
        value: control.node.audio ? Math.min(100, control.percent) : -1
        onMoved: value => {
            control.node.audio.volume = value / 100;
            control.node.audio.muted = false;
        }

        Text {
            anchors.centerIn: parent
            text: control.icon(false)
            color: Theme.accentText
            font.family: Theme.fontIcon
            font.pixelSize: 16
        }
    }
    // ---------- Volume ----------

    // ---------- Mute ----------
    Rectangle {
        id: muteButton
        anchors.right: parent.right
        width: 40
        height: 40
        radius: Theme.corner(20)
        color: control.muted ? Theme.accent : Theme.surfaceHi
        opacity: muteMouse.containsMouse ? 0.8 : 1

        Behavior on color {
            ColorAnimation { duration: Theme.animMed }
        }

        Text {
            anchors.centerIn: parent
            text: control.icon(true)
            color: control.muted ? Theme.accentText : Theme.text
            font.family: Theme.fontIcon
            font.pixelSize: 16
        }

        MouseArea {
            id: muteMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (control.node.audio)
                    control.node.audio.muted = !control.muted;
            }
        }
    }
    // ---------- Mute ----------
}
