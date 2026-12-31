// BluetoothDeviceRow.qml
// One Bluetooth device with its state and the matching buttons: connect and
// forget for paired devices, pair for new ones.

// ---------- Imports ----------
import QtQuick
import Quickshell.Bluetooth
import qs
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: row
    required property var device        // BluetoothDevice

    readonly property var action: BluetoothActions.stateOf(device)
    readonly property bool pairing: action.kind === "pair"
    readonly property bool busy: action.kind !== "" || device.state === BluetoothDeviceState.Connecting
        || device.state === BluetoothDeviceState.Disconnecting
    readonly property string problem: device.connected || busy ? "" : action.problem
    // ---------- Properties ----------

    // ---------- Status ----------
    readonly property string status: {
        if (action.hint !== "")
            return action.hint;
        if (pairing)
            return "Pairing…";
        if (action.kind === "connect" || device.state === BluetoothDeviceState.Connecting)
            return "Connecting…";
        if (device.state === BluetoothDeviceState.Disconnecting)
            return "Disconnecting…";
        if (problem !== "")
            return problem;
        if (!device.connected)
            return device.paired ? "Not connected" : "New device";
        return "Connected" + (device.batteryAvailable ? " · Battery " + Math.round(device.battery * 100) + "%" : "");
    }
    // ---------- Status ----------

    // ---------- Properties ----------
    width: parent ? parent.width : implicitWidth
    implicitHeight: Math.max(44, texts.implicitHeight + 8)
    // ---------- Properties ----------

    // ---------- Icon and Texts ----------
    SettingsText {
        id: symbol
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        horizontalAlignment: Text.AlignHCenter
        text: BluetoothInfo.kindOf(row.device).icon
        color: row.device.connected ? Theme.accent : Theme.textMuted
        font.family: Theme.fontIcon
        font.pixelSize: 20
    }

    Column {
        id: texts
        anchors {
            left: symbol.right
            leftMargin: 14
            right: buttons.left
            rightMargin: 14
            verticalCenter: parent.verticalCenter
        }
        spacing: 2

        SettingsText {
            width: parent.width
            elide: Text.ElideRight
            text: row.device.name || row.device.address
            font.weight: row.device.connected ? Font.Bold : Font.Normal
        }

        SettingsText {
            width: parent.width
            wrapMode: Text.WordWrap
            text: row.status
            color: row.problem !== "" ? Theme.error : Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
    }
    // ---------- Icon and Texts ----------

    // ---------- Buttons ----------
    Row {
        id: buttons
        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        spacing: 6

        // Asks once more, the device has to be paired again afterwards.
        SettingsButton {
            visible: row.device.paired
            text: forgetReset.running ? "Really forget?" : "Forget"
            selected: forgetReset.running
            onClicked: {
                if (forgetReset.running) {
                    BluetoothActions.clear(row.device);
                    row.device.forget();
                } else
                    forgetReset.restart();
            }
        }

        SettingsButton {
            text: row.pairing ? "Cancel" : !row.device.paired ? "Pair"
                : row.device.connected ? "Disconnect" : "Connect"
            enabled: row.pairing || !row.busy
            onClicked: {
                if (row.pairing) {
                    BluetoothActions.cancel(row.device);
                } else if (!row.device.paired) {
                    BluetoothActions.pair(row.device);
                } else if (row.device.connected) {
                    BluetoothActions.clear(row.device);
                    row.device.disconnect();
                } else {
                    BluetoothActions.connect(row.device);
                }
            }
        }
    }

    Timer {
        id: forgetReset
        interval: 3000
    }
    // ---------- Buttons ----------
}
