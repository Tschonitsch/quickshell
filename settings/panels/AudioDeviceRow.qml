// AudioDeviceRow.qml
// One audio device: click the name to use it, the slider sets its volume and
// the button on the right mutes it. In a narrow window the slider moves below.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: row
    required property var node          // PwNode, has to be tracked
    property bool selected: false
    signal activated()

    readonly property bool narrow: width < 700
    // ---------- Properties ----------

    // ---------- Texts ----------
    readonly property string name: node.nickname || node.description || node.name
    readonly property string connection: {
        const types = [["bluez", "Bluetooth"], ["usb", "USB"], ["hdmi", "HDMI"],
            ["iec958", "Digital"], ["analog", "Analog"]];
        return types.find(type => node.name.includes(type[0]))?.[1] ?? "";
    }

    width: parent ? parent.width : implicitWidth
    implicitHeight: volume.y + volume.height
    // ---------- Texts ----------

    // ---------- Selection ----------
    Item {
        // ---------- Properties ----------
        id: details
        width: row.narrow ? parent.width : 380
        height: 40
        // ---------- Properties ----------

        // ---------- Radio ----------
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
                radius: Theme.corner(5)
                color: Theme.accent
                scale: row.selected ? 1 : 0

                Behavior on scale {
                    NumberAnimation { duration: Theme.animMed }
                }
            }
        }
        // ---------- Radio ----------

        // ---------- Name and State ----------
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
        // ---------- Name and State ----------

        // ---------- Mouse ----------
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
        // ---------- Mouse ----------
    }
    // ---------- Selection ----------

    // ---------- Volume ----------
    AudioVolume {
        id: volume
        x: row.narrow ? 0 : details.width
        y: row.narrow ? details.height + 6 : 0
        width: parent.width - x
        node: row.node
    }
    // ---------- Volume ----------
}
