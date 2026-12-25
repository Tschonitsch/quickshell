// VpnButton.qml
// State of Mullvad VPN, the ring is full while connected. Clicking opens its app.

import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.bar.popouts

BarButton {
    id: vpn
    // Answer of "mullvad status --json", null while it is unknown
    property var answer: null
    readonly property bool connected: answer?.state === "connected"

    ringed: true
    ringFraction: connected ? 1 : 0
    text: connected ? "\udb82\udfc4" : "\udb82\udd9c"
    color: answer?.state === "error" ? Theme.error : connected ? Theme.accent : Theme.textMuted
    details: Component {
        VpnPopout { answer: vpn.answer }
    }
    onClicked: Quickshell.execDetached(["mullvad-vpn"])

    Process {
        id: reader
        running: true
        command: ["mullvad", "status", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    vpn.answer = JSON.parse(text);
                } catch (problem) {
                    vpn.answer = null;      // Mullvad is not running
                }
            }
        }
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: reader.running = true
    }
}
