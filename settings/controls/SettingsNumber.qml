// SettingsNumber.qml
// Number to type in, with minus and plus buttons beside it.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Row {
    // ---------- Properties ----------
    id: control
    property int value: 0
    property int step: 10
    signal moved(int value)

    spacing: 6
    // ---------- Properties ----------

    // ---------- Minus Button ----------
    SettingsButton {
        text: "−"
        onClicked: control.moved(control.value - control.step)
    }
    // ---------- Minus Button ----------

    // ---------- Number Field ----------
    Rectangle {
        width: 80
        height: 32
        radius: Theme.corner(12)
        color: Theme.surfaceHi
        border.width: input.activeFocus ? 1 : 0
        border.color: Theme.accent

        TextInput {
            id: input
            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            validator: IntValidator { bottom: -30000; top: 30000 }
            color: Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.accentText
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal

            // Typing replaces a binding, so the value is written here.
            function show() {
                text = control.value;
            }
            Component.onCompleted: show()
            onEditingFinished: {
                const typed = parseInt(text);
                if (!isNaN(typed) && typed !== control.value)
                    control.moved(typed);
                show();
            }
            onAccepted: focus = false
        }
    }
    // ---------- Number Field ----------

    // ---------- On Value Changed ----------
    onValueChanged: input.show()
    // ---------- On Value Changed ----------

    // ---------- Plus Button ----------
    SettingsButton {
        text: "+"
        onClicked: control.moved(control.value + control.step)
    }
    // ---------- Plus Button ----------
}
