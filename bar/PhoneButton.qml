// PhoneButton.qml
// The phone paired with KDE Connect, the ring shows its charge. Files dragged
// onto the icon open the panel, where they are dropped. Hidden without KDE
// Connect.

import QtQuick
import Quickshell
import qs
import qs.bar.popouts

BarButton {
    id: button
    readonly property int charge: PhoneStore.reachable ? PhoneStore.charge : -1

    visible: PhoneStore.installed
    symbol: true
    ringFraction: charge / 100
    status: charge >= 0 ? charge : ""
    text: "\udb80\udd1c"
    color: !PhoneStore.reachable ? Theme.textMuted
        : charge >= 0 && charge <= 15 && !PhoneStore.charging ? Theme.error : Theme.accent
    details: Component {
        PhonePopout {
            onCloseRequested: button.popouts.close()
        }
    }
    onClicked: {
        popouts.close();
        Quickshell.execDetached(["kdeconnect-app"]);
    }

    DropArea {
        anchors.fill: parent
        onEntered: button.popouts.enter(button, button.details)
        onExited: button.popouts.leave(button)
        onDropped: drop => PhoneStore.sendDrop(drop.urls, drop.text)
    }
}
