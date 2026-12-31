// BluetoothDeviceCard.qml
// One paired device in the Bluetooth popout: kind, state, charge and a button to
// connect or disconnect it.

// ---------- Imports ----------
import QtQuick
import Quickshell.Bluetooth
import qs
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: card
    required property var device        // BluetoothDevice
    readonly property var kind: BluetoothInfo.kindOf(device)
    readonly property int charge: BluetoothInfo.charge(device)
    readonly property bool low: charge >= 0 && charge <= 15
    readonly property var action: BluetoothActions.stateOf(device)
    readonly property bool connecting: action.kind !== "" || device.state === BluetoothDeviceState.Connecting
    readonly property bool busy: connecting || device.state === BluetoothDeviceState.Disconnecting
    readonly property string problem: device.connected || busy ? "" : action.problem

    implicitHeight: content.height + 24
    radius: Theme.corner(20)
    color: Theme.surface
    // ---------- Properties ----------

    // ---------- Content ----------
    Column {
        // ---------- Properties ----------
        id: content
        x: 14
        y: 12
        width: parent.width - 28
        spacing: 10
        // ---------- Properties ----------

        // ---------- Name and State ----------
        Item {
            // ---------- Properties ----------
            width: parent.width
            height: Math.max(38, texts.implicitHeight)
            // ---------- Properties ----------

            // ---------- Symbol ----------
            SettingsText {
                id: symbol
                anchors.verticalCenter: parent.verticalCenter
                width: 26
                horizontalAlignment: Text.AlignHCenter
                text: card.kind.icon
                color: card.device.connected ? Theme.accent : Theme.textMuted
                font.family: Theme.fontIcon
                font.pixelSize: 20
            }
            // ---------- Symbol ----------

            // ---------- Texts ----------
            Column {
                id: texts
                anchors {
                    left: symbol.right
                    leftMargin: 12
                    right: button.left
                    rightMargin: 10
                    verticalCenter: parent.verticalCenter
                }
                spacing: 2

                SettingsText {
                    width: parent.width
                    elide: Text.ElideRight
                    text: card.device.name || card.device.address
                    font.weight: Font.DemiBold
                }

                SettingsText {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: card.problem !== "" ? card.problem
                        : card.action.hint !== "" ? card.action.hint
                        : card.kind.name + " · " + (card.connecting ? "Connecting…"
                        : card.device.state === BluetoothDeviceState.Disconnecting ? "Disconnecting…"
                        : card.device.connected ? "Connected" : "Not connected")
                    color: card.problem !== "" ? Theme.error : Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
            // ---------- Texts ----------

            // ---------- Button ----------
            SettingsButton {
                id: button
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                text: card.device.connected ? "Disconnect" : "Connect"
                enabled: !card.busy
                onClicked: {
                    if (card.device.connected) {
                        BluetoothActions.clear(card.device);
                        card.device.disconnect();
                    } else {
                        BluetoothActions.connect(card.device);
                    }
                }
            }
            // ---------- Button ----------
        }
        // ---------- Name and State ----------

        // ---------- Charge ----------
        Item {
            visible: card.charge >= 0
            width: parent.width
            height: 16

            Rectangle {
                id: track
                anchors {
                    left: parent.left
                    right: percent.left
                    rightMargin: 12
                    verticalCenter: parent.verticalCenter
                }
                height: 6
                radius: Theme.corner(3)
                color: Theme.surfaceHi

                Rectangle {
                    width: Math.max(height, parent.width * card.charge / 100)
                    height: parent.height
                    radius: parent.radius
                    color: card.low ? Theme.error : Theme.accent
                }
            }

            SettingsText {
                id: percent
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                text: "Battery " + card.charge + "%"
                color: card.low ? Theme.error : Theme.text
                font.pixelSize: Theme.fontSizeSmall
            }
        }
        // ---------- Charge ----------

        // ---------- Details ----------
        Item {
            visible: card.device.connected
            width: parent.width
            height: address.height

            SettingsText {
                text: card.device.trusted ? "Reconnects by itself" : "Connects only by hand"
                color: Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }

            SettingsText {
                id: address
                anchors.right: parent.right
                text: card.device.address
                color: Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }
        }
        // ---------- Details ----------
    }
    // ---------- Content ----------
}
