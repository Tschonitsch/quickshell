// VpnSwitch.qml
// One Mullvad setting that is on or off.

import QtQuick
import qs.settings.controls

SettingsRow {
    id: row
    property bool checked: false
    signal toggled()

    SettingsSwitch {
        checked: row.checked
        onToggled: row.toggled()
    }
}
