// SettingsChoice.qml
// Picks one of several options: [{ label, value }].

import QtQuick

Row {
    id: choice
    property var options: []
    property var value
    signal selected(var value)

    spacing: 6

    Repeater {
        model: choice.options

        SettingsButton {
            required property var modelData
            text: modelData.label
            selected: modelData.value === choice.value
            onClicked: choice.selected(modelData.value)
        }
    }
}
