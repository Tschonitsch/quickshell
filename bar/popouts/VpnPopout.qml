// VpnPopout.qml
// State of Mullvad VPN and, while connected, the location of the server.

import QtQuick
import qs
import qs.bar.popouts

PopoutPage {
    id: page
    property string status
    property string location

    title: "Mullvad VPN"
    icon: status === "Connected" ? "\udb82\udfc4" : "\udb82\udd9c"

    PopoutRow {
        label: "Status"
        value: page.status || "Unknown"
        valueColor: page.status === "Connected" ? Theme.accent : Theme.text
    }

    PopoutRow {
        label: "Location"
        value: page.status === "Connected" ? page.location : ""
    }
}
