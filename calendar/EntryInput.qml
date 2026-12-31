// EntryInput.qml
// Line to type a new appointment or note into. Enter adds it.

// ---------- Imports ----------
import QtQuick
import qs
import qs.calendar
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: field
    property string placeholder         // or what went wrong with the last one
    readonly property alias text: input.text
    readonly property alias focused: input.activeFocus
    signal added(string text)
    // ---------- Properties ----------

    // ---------- Focus Input ----------
    function focusInput() {
        input.forceActiveFocus();
    }
    // ---------- Focus Input ----------

    // ---------- Properties ----------
    implicitHeight: 36
    radius: Theme.corner(height / 2)
    color: Theme.surfaceHi
    border.width: input.activeFocus ? 2 : 0
    border.color: Theme.accent
    // ---------- Properties ----------

    // ---------- Input ----------
    TextInput {
        id: input
        anchors {
            fill: parent
            leftMargin: 16
            rightMargin: 16
        }
        clip: true
        verticalAlignment: TextInput.AlignVCenter
        selectByMouse: true
        color: Theme.text
        selectionColor: Theme.accent
        selectedTextColor: Theme.accentText
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeNormal
        onAccepted: {
            if (text.trim() === "")
                return;
            field.added(text);
            clear();
        }
        Keys.onEscapePressed: event => {
            event.accepted = length > 0;    // otherwise it closes the window
            clear();
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            elide: Text.ElideRight
            visible: input.length === 0
            text: Calcurse.error || field.placeholder
            color: Calcurse.error ? Theme.error : Theme.textMuted
            font: input.font
        }
    }
    // ---------- Input ----------
}
