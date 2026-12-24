// AudioDeviceRow.qml
// One audio device: click the name to use it, the slider sets its volume and
// the button on the right mutes it. In a narrow window the slider moves below.

import QtQuick
import qs
import qs.settings.controls

Item {
    id: row
    required property var node          // PwNode, has to be tracked
    property bool selected: false
    signal activated()

    readonly property bool isOutput: node.isSink
    readonly property bool muted: node.audio?.muted ?? false
    readonly property int percent: Math.round((node.audio?.volume ?? 0) * 100)
    readonly property bool narrow: width < 700

    // ---------- Texts ----------
    readonly property string name: node.nickname || node.description || node.name
    readonly property string connection: {
        const types = [["bluez", "Bluetooth"], ["usb", "USB"], ["hdmi", "HDMI"],
            ["iec958", "Digital"], ["analog", "Analog"]];
        return types.find(type => node.name.includes(type[0]))?.[1] ?? "";
    }

    function icon(silent) {
        if (!isOutput)
            return silent ? "\uf131" : "\uf130";
        if (silent)
            return "\udb81\udf5f";
        return percent === 0 ? "\uf026" : percent < 50 ? "\uf027" : "\uf028";
    }

    width: parent ? parent.width : implicitWidth
    implicitHeight: volume.y + volume.height

    // ---------- Selection ----------
    Item {
        id: details
        width: row.narrow ? parent.width : 380
        height: 40

        // Radio button
        Rectangle {
            id: radio
            anchors.verticalCenter: parent.verticalCenter
            width: 20
            height: 20
            radius: Theme.corner(10)
            color: "transparent"
            border.width: 2
            border.color: row.selected || mouse.containsMouse ? Theme.accent : Theme.textMuted

            Rectangle {
                anchors.centerIn: parent
                width: 10
                height: 10
                radius: 5
                color: Theme.accent
                scale: row.selected ? 1 : 0

                Behavior on scale {
                    NumberAnimation { duration: Theme.animMed }
                }
            }
        }

        Column {
            anchors {
                left: radio.right
                leftMargin: 14
                right: parent.right
                rightMargin: 14
                verticalCenter: parent.verticalCenter
            }
            spacing: 2

            Text {
                width: parent.width
                elide: Text.ElideRight
                text: row.name
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeNormal
                font.weight: row.selected ? Font.Bold : Font.Normal
            }

            Text {
                visible: text !== ""
                text: [row.connection, row.selected ? "in use" : ""]
                    .filter(part => part !== "").join(" · ")
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!row.selected)
                    row.activated();
            }
        }
    }

    // ---------- Volume ----------
    SettingsSlider {
        id: volume
        x: row.narrow ? 0 : details.width
        y: row.narrow ? details.height + 6 : 0
        width: parent.width - x - muteButton.width - 12
        opacity: row.muted ? 0.45 : 1
        // Volumes above 100 % are possible elsewhere, but not on this slider.
        value: row.node.audio ? Math.min(100, row.percent) : -1
        onMoved: value => {
            row.node.audio.volume = value / 100;
            row.node.audio.muted = false;
        }

        Text {
            anchors.centerIn: parent
            text: row.icon(false)
            color: Theme.accentText
            font.family: Theme.fontIcon
            font.pixelSize: 16
        }
    }

    // ---------- Mute ----------
    Rectangle {
        id: muteButton
        anchors.right: parent.right
        y: volume.y
        width: 40
        height: 40
        radius: Theme.corner(20)
        color: row.muted ? Theme.accent : Theme.surfaceHi
        opacity: muteMouse.containsMouse ? 0.8 : 1

        Behavior on color {
            ColorAnimation { duration: Theme.animMed }
        }

        Text {
            anchors.centerIn: parent
            text: row.icon(true)
            color: row.muted ? Theme.accentText : Theme.text
            font.family: Theme.fontIcon
            font.pixelSize: 16
        }

        MouseArea {
            id: muteMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (row.node.audio)
                    row.node.audio.muted = !row.muted;
            }
        }
    }
}
