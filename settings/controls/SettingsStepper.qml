// SettingsStepper.qml
// Number with minus and plus buttons. The owner stores the value on moved().

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Row {
    // ---------- Properties ----------
    id: stepper
    property int value: 0
    property int from: 0
    property int to: 10
    property int step: 1
    property string suffix
    property string text: value + suffix    // shown between the buttons
    signal moved(int value)

    spacing: 6
    // ---------- Properties ----------

    // ---------- Minus Button ----------
    SettingsButton {
        text: "−"
        enabled: stepper.value > stepper.from
        onClicked: stepper.moved(Math.max(stepper.from, stepper.value - stepper.step))
    }
    // ---------- Minus Button ----------

    // ---------- Value Text ----------
    Text {
        width: Math.max(52, implicitWidth)
        height: 32
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: stepper.text
        color: Theme.text
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeNormal
        font.weight: Font.DemiBold
    }
    // ---------- Value Text ----------

    // ---------- Plus Button ----------
    SettingsButton {
        text: "+"
        enabled: stepper.value < stepper.to
        onClicked: stepper.moved(Math.min(stepper.to, stepper.value + stepper.step))
    }
    // ---------- Plus Button ----------
}
