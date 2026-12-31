// VpnSwitch.qml
// One Mullvad setting that is on or off.

// ---------- Imports ----------
import QtQuick
import qs.settings.controls
// ---------- Imports ----------

SettingsRow {
    // ---------- Properties ----------
    id: row
    property bool checked: false
    signal toggled()
    // ---------- Properties ----------

    // ---------- Settings Switch ----------
    SettingsSwitch {
        checked: row.checked
        onToggled: row.toggled()
    }
    // ---------- Settings Switch ----------
}
