// VpnButton.qml
// State of Mullvad VPN, the ring is full while connected. The panel below
// has its settings, clicking opens its app.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.bar.popouts
// ---------- Imports ----------

BarButton {
    // ---------- Properties ----------
    id: vpn
    // Answer of "mullvad status --json", null while it is unknown
    property var answer: null
    readonly property bool connected: answer?.state === "connected"

    symbol: true
    ringFraction: connected ? 1 : 0
    text: connected ? "\udb82\udfc4" : "\udb82\udd9c"
    color: answer?.state === "error" ? Theme.error : connected ? Theme.accent : Theme.textMuted
    // ---------- Properties ----------
    // ---------- Details ----------
    details: Component {
        VpnPopout {
            answer: vpn.answer
            onRefreshRequested: reader.running = true
            onAppRequested: {
                vpn.popouts.close();
                Quickshell.execDetached(["mullvad-vpn"]);
            }
        }
    }
    // ---------- Details ----------
    // ---------- On Clicked ----------
    onClicked: Quickshell.execDetached(["mullvad-vpn"])
    // ---------- On Clicked ----------

    // ---------- Reader ----------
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
    // ---------- Reader ----------

    // ---------- Refresh Timer ----------
    Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: reader.running = true
    }
    // ---------- Refresh Timer ----------
}
