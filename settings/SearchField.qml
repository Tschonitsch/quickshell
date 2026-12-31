// SearchField.qml
// Input of a search, in the sidebar and on pages with long lists.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: field
    property alias text: input.text
    property string placeholder: "Search"
    signal moved(int step)      // arrow keys
    signal accepted()
    // ---------- Properties ----------

    // ---------- Focus Input ----------
    function focusInput() {
        input.forceActiveFocus();
        input.selectAll();
    }
    // ---------- Focus Input ----------

    // ---------- Properties ----------
    height: 44
    radius: Theme.corner(height / 2)
    color: Theme.surfaceHi
    // ---------- Properties ----------

    // ---------- Glass ----------
    Text {
        id: glass
        x: 16
        width: 20
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignHCenter
        text: "\uf002"
        color: Theme.textMuted
        font.family: Theme.fontIcon
        font.pixelSize: Theme.fontSizeNormal
    }
    // ---------- Glass ----------

    // ---------- Input ----------
    TextInput {
        id: input
        anchors {
            left: glass.right
            leftMargin: 12
            right: clear.left
            top: parent.top
            bottom: parent.bottom
        }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        color: Theme.text
        selectionColor: Theme.accent
        selectedTextColor: Theme.accentText
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeNormal

        // ---------- Keyboard ----------
        // Esc empties the field first, only then it closes the window.
        Keys.onShortcutOverride: event => {
            event.accepted = event.key === Qt.Key_Escape && text !== "";
        }
        Keys.onEscapePressed: text = ""
        Keys.onUpPressed: field.moved(-1)
        Keys.onDownPressed: field.moved(1)
        onAccepted: field.accepted()

        Text {
            anchors.fill: parent
            verticalAlignment: Text.AlignVCenter
            visible: input.text === ""
            text: field.placeholder
            color: Theme.textMuted
            font: input.font
        }
        // ---------- Keyboard ----------
    }
    // ---------- Input ----------

    // ---------- Clear ----------
    Text {
        id: clear
        anchors.right: parent.right
        width: 40
        height: parent.height
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        opacity: input.text !== "" ? 1 : 0
        text: "\uf00d"
        color: clearMouse.containsMouse ? Theme.text : Theme.textMuted
        font.family: Theme.fontIcon
        font.pixelSize: Theme.fontSizeNormal

        MouseArea {
            id: clearMouse
            anchors.fill: parent
            enabled: input.text !== ""
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                input.text = "";
                input.forceActiveFocus();
            }
        }
    }
    // ---------- Clear ----------
}
