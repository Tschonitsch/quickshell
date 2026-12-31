// WifiNetworkRow.qml
// One Wi-Fi network: connect, disconnect and forget. New networks ask for
// their password below the name.

// ---------- Imports ----------
import QtQuick
import Quickshell.Networking
import qs
import qs.settings.controls
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: row
    required property var network       // WifiNetwork
    property bool asking: false         // password field is open
    property string problem

    readonly property int signalPercent: Math.round(network.signalStrength * 100)
    readonly property bool open: network.security === WifiSecurityType.Open
        || network.security === WifiSecurityType.Owe
    readonly property bool usesPassword: [WifiSecurityType.Sae, WifiSecurityType.Wpa2Psk,
        WifiSecurityType.WpaPsk].includes(network.security)
    readonly property bool busy: network.state === ConnectionState.Connecting
        || network.state === ConnectionState.Disconnecting
    // ---------- Properties ----------

    // ---------- Status ----------
    readonly property string status: {
        if (network.state === ConnectionState.Connecting)
            return "Connecting…";
        if (network.state === ConnectionState.Disconnecting)
            return "Disconnecting…";
        if (problem !== "")
            return problem;
        const parts = [signalPercent + "%"];
        if (network.connected)
            parts.unshift("Connected");
        else if (network.known)
            parts.unshift("Saved");
        if (open)
            parts.push("Open");
        else if (!usesPassword && !network.known)
            parts.push("Not supported here");
        return parts.join(" · ");
    }
    // ---------- Status ----------

    // ---------- Properties ----------
    width: parent ? parent.width : implicitWidth
    spacing: 8
    // ---------- Properties ----------

    // ---------- Actions ----------
    function ask() {
        asking = true;
        password.text = "";
        password.forceActiveFocus();
    }

    function connectNow() {
        problem = "";
        if (network.known || open)
            network.connect();
        else
            ask();
    }

    function submit() {
        // WPA passwords have 8 to 63 characters, 64 are a raw key.
        if (password.text.length < 8 || password.text.length > 64) {
            problem = "The password needs at least 8 characters";
            return;
        }
        problem = "";
        network.connectWithPsk(password.text);
        password.text = "";
        asking = false;
    }

    Connections {
        target: row.network

        function onConnectionFailed(reason) {
            const rejected = reason === ConnectionFailReason.NoSecrets
                || reason === ConnectionFailReason.WifiAuthTimeout;
            row.problem = rejected ? "Wrong password?" : "Could not connect";
            if (rejected && row.usesPassword)
                row.ask();
        }

        function onConnectedChanged() {
            if (row.network.connected) {
                row.problem = "";
                row.asking = false;
            }
        }
    }
    // ---------- Actions ----------

    // ---------- Network ----------
    Item {
        // ---------- Properties ----------
        width: parent.width
        height: 44
        // ---------- Properties ----------

        // ---------- Symbol ----------
        SettingsText {
            id: symbol
            anchors.verticalCenter: parent.verticalCenter
            width: 32
            horizontalAlignment: Text.AlignHCenter
            // Four steps of the signal
            text: ["\udb82\udd1f", "\udb82\udd22", "\udb82\udd25", "\udb82\udd28"][
                Math.min(3, Math.floor(row.signalPercent / 25))]
            color: row.network.connected ? Theme.accent : Theme.textMuted
            font.family: Theme.fontIcon
            font.pixelSize: 20
        }
        // ---------- Symbol ----------

        // ---------- Name and Status ----------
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
                text: row.network.name
                font.weight: row.network.connected ? Font.Bold : Font.Normal
            }

            SettingsText {
                width: parent.width
                elide: Text.ElideRight
                text: row.status
                color: row.problem !== "" && !row.busy ? Theme.error : Theme.textMuted
                font.pixelSize: Theme.fontSizeSmall
            }
        }
        // ---------- Name and Status ----------

        // ---------- Buttons ----------
        Row {
            id: buttons
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
            }
            spacing: 6

            // Asks once more, the password is gone afterwards.
            SettingsButton {
                visible: row.network.known
                text: forgetReset.running ? "Really forget?" : "Forget"
                selected: forgetReset.running
                onClicked: {
                    if (forgetReset.running)
                        row.network.forget();
                    else
                        forgetReset.restart();
                }
            }

            SettingsButton {
                visible: row.network.known || row.open || row.usesPassword
                enabled: !row.busy
                text: row.network.connected ? "Disconnect" : row.asking ? "Cancel" : "Connect"
                onClicked: {
                    if (row.network.connected)
                        row.network.disconnect();
                    else if (row.asking)
                        row.asking = false;
                    else
                        row.connectNow();
                }
            }
        }
        // ---------- Buttons ----------
    }
    // ---------- Network ----------

    // ---------- Password ----------
    Rectangle {
        visible: row.asking
        width: parent.width
        height: 40
        radius: Theme.corner(20)
        color: Theme.surfaceHi

        TextInput {
            id: password
            anchors {
                left: parent.left
                leftMargin: 18
                right: show.left
                rightMargin: 10
                top: parent.top
                bottom: parent.bottom
            }
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            selectByMouse: true
            echoMode: show.selected ? TextInput.Normal : TextInput.Password
            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
            color: Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.accentText
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
            onAccepted: row.submit()

            SettingsText {
                anchors.verticalCenter: parent.verticalCenter
                visible: password.text === ""
                text: "Password, then Enter"
                color: Theme.textMuted
            }
        }

        SettingsButton {
            id: show
            anchors {
                right: parent.right
                rightMargin: 4
                verticalCenter: parent.verticalCenter
            }
            text: selected ? "Hide" : "Show"
            onClicked: selected = !selected
        }
    }

    Timer {
        id: forgetReset
        interval: 3000
    }
    // ---------- Password ----------
}
