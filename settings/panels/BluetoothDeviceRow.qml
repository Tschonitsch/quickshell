// BluetoothDeviceRow.qml
// One Bluetooth device with its state and the matching buttons: connect and
// forget for paired devices, pair for new ones.

import QtQuick
import Quickshell.Bluetooth
import qs
import qs.settings.controls

Item {
    id: row
    required property var device        // BluetoothDevice

    readonly property bool busy: device.pairing || device.state === BluetoothDeviceState.Connecting
        || device.state === BluetoothDeviceState.Disconnecting
    property bool wasConnecting: false
    property bool wasPairing: false
    property string problem

    readonly property string status: {
        if (device.pairing)
            return "Pairing…";
        if (device.state === BluetoothDeviceState.Connecting)
            return "Connecting…";
        if (device.state === BluetoothDeviceState.Disconnecting)
            return "Disconnecting…";
        if (problem !== "")
            return problem;
        if (!device.connected)
            return device.paired ? "Not connected" : "New device";
        return "Connected" + (device.batteryAvailable ? " · Battery " + Math.round(device.battery * 100) + "%" : "");
    }

    // Icon names of BlueZ, e.g. "audio-headset" or "input-mouse"
    readonly property string glyph: {
        const kinds = [["audio", "\uf025"], ["mouse", "\udb80\udf7d"], ["keyboard", "\uf11c"],
            ["gaming", "\uf11b"], ["phone", "\uf10b"], ["computer", "\uf108"]];
        return kinds.find(kind => device.icon.includes(kind[0]))?.[1] ?? "\udb80\udcaf";
    }

    width: parent ? parent.width : implicitWidth
    implicitHeight: 44

    // ---------- Results ----------
    Connections {
        target: row.device

        function onStateChanged() {
            const state = row.device.state;
            if (state === BluetoothDeviceState.Connecting)
                row.problem = "";
            else if (state === BluetoothDeviceState.Disconnected && row.wasConnecting)
                row.problem = "Could not connect";
            row.wasConnecting = state === BluetoothDeviceState.Connecting;
        }

        function onPairingChanged() {
            if (row.device.pairing) {
                row.problem = "";
                row.wasPairing = true;
            } else if (row.wasPairing) {
                row.wasPairing = false;
                // The result may arrive slightly later than the end of pairing.
                pairingResult.restart();
            }
        }
    }

    Timer {
        id: pairingResult
        interval: 300
        onTriggered: {
            if (!row.device.paired) {
                row.problem = "Could not pair";
                return;
            }
            row.device.trusted = true;      // may reconnect by itself later
            if (!row.device.connected)
                row.device.connect();
        }
    }

    // ---------- Icon and Texts ----------
    SettingsText {
        id: symbol
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        horizontalAlignment: Text.AlignHCenter
        text: row.glyph
        color: row.device.connected ? Theme.accent : Theme.textMuted
        font.family: Theme.fontIcon
        font.pixelSize: 20
    }

    Column {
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
            text: row.status
            color: row.problem !== "" && !row.busy ? Theme.error : Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
    }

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
                if (forgetReset.running)
                    row.device.forget();
                else
                    forgetReset.restart();
            }
        }

        SettingsButton {
            text: row.device.pairing ? "Cancel" : !row.device.paired ? "Pair"
                : row.device.connected ? "Disconnect" : "Connect"
            enabled: row.device.pairing || !row.busy
            onClicked: {
                if (row.device.pairing)
                    row.device.cancelPair();
                else if (!row.device.paired)
                    row.device.pair();
                else if (row.device.connected)
                    row.device.disconnect();
                else
                    row.device.connect();
            }
        }
    }

    Timer {
        id: forgetReset
        interval: 3000
    }
}
