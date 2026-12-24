// VpnButton.qml
// State of Mullvad VPN. Clicking opens its app.

import QtQuick
import Quickshell
import Quickshell.Io
import qs.bar.popouts

BarButton {
    id: vpn
    property string status: ""      // first word of "mullvad status"
    property string location: ""

    text: status === "Connected" ? "\udb82\udfc4" : "\udb82\udd9c"
    details: Component {
        VpnPopout {
            status: vpn.status
            location: vpn.location
        }
    }
    onClicked: Quickshell.execDetached(["mullvad-vpn"])

    Process {
        id: reader
        running: true
        command: ["mullvad", "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                vpn.status = text.match(/^\w+/)?.[0] ?? "";
                vpn.location = text.match(/Visible location:\s*([^.\n]+)/)?.[1] ?? "";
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
