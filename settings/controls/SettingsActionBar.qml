// SettingsActionBar.qml
// Line with a text on the left and buttons on the right. Actions that can do
// harm are asked for first with ask(), the buttons are replaced meanwhile.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: bar
    property string text
    default property alias buttons: actions.data
    // ---------- Properties ----------

    // ---------- Confirmation ----------
    property string question
    property string answer
    property var action: null
    readonly property bool asking: action !== null

    function ask(question, answer, action) {
        bar.question = question;
        bar.answer = answer;
        bar.action = action;
    }

    function cancel() {
        action = null;
    }

    width: parent ? parent.width : implicitWidth
    height: 36
    // ---------- Confirmation ----------

    // ---------- Text ----------
    SettingsText {
        anchors {
            left: parent.left
            leftMargin: 12
            right: bar.asking ? confirmation.left : actions.left
            rightMargin: 16
            verticalCenter: parent.verticalCenter
        }
        elide: Text.ElideRight
        maximumLineCount: 1
        text: bar.asking ? bar.question : bar.text
        color: bar.asking ? Theme.error : Theme.textDim
        font.pixelSize: Theme.fontSizeSmall
    }
    // ---------- Text ----------

    // ---------- Buttons ----------
    Row {
        id: actions
        visible: !bar.asking
        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        spacing: 6
    }

    Row {
        id: confirmation
        visible: bar.asking
        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        spacing: 6

        SettingsButton {
            text: "Cancel"
            onClicked: bar.cancel()
        }

        SettingsButton {
            text: bar.answer
            selected: true
            onClicked: {
                const action = bar.action;
                bar.cancel();
                action();
            }
        }
    }
    // ---------- Buttons ----------
}
