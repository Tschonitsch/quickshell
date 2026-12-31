// SettingsChoice.qml
// Picks one of several options: [{ label, value, icon }], the icon is optional.

// ---------- Imports ----------
import QtQuick
// ---------- Imports ----------

Row {
    // ---------- Properties ----------
    id: choice
    property var options: []
    property var value
    signal selected(var value)

    spacing: 6
    // ---------- Properties ----------

    // ---------- Options ----------
    Repeater {
        model: choice.options

        SettingsButton {
            required property var modelData
            text: modelData.label
            icon: modelData.icon ?? ""
            selected: modelData.value === choice.value
            onClicked: choice.selected(modelData.value)
        }
    }
    // ---------- Options ----------
}
