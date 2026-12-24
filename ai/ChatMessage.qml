// ChatMessage.qml
// One message: a bubble on the right for the user, plain text for the AI.

import QtQuick
import Quickshell
import qs

Item {
    id: message
    property bool fromUser: false
    property bool failed: false
    property string content
    property string placeholder         // shown until the answer starts

    implicitHeight: bubble.height + (copy.visible ? copy.height + 4 : 0)

    // Markdown could load pictures from the internet, so they stay text.
    function withoutImages(text) {
        return text.replace(/!\[/g, "[").replace(/<(?=\s*img)/gi, "<\u200b");
    }

    // ---------- Text ----------
    Rectangle {
        id: bubble
        anchors.right: message.fromUser ? parent.right : undefined
        width: message.fromUser
            ? Math.min(measure.implicitWidth + 32, parent.width * 0.85) : parent.width
        height: body.implicitHeight + (message.fromUser ? 20 : 4)
        radius: Theme.corner(18)
        color: message.fromUser ? Theme.surfaceHi : "transparent"

        // Width of the text without line breaks
        Text {
            id: measure
            visible: false
            text: message.fromUser ? message.content : ""
            textFormat: Text.PlainText
            font: body.font
        }

        TextEdit {
            id: body
            anchors {
                left: parent.left
                right: parent.right
                margins: message.fromUser ? 16 : 4
                verticalCenter: parent.verticalCenter
            }
            text: message.content === "" ? message.placeholder
                : message.fromUser || message.failed ? message.content
                : message.withoutImages(message.content)
            textFormat: message.fromUser || message.failed || message.content === ""
                ? TextEdit.PlainText : TextEdit.MarkdownText
            readOnly: true
            selectByMouse: true
            wrapMode: TextEdit.Wrap
            color: message.failed ? Theme.error
                : message.content === "" ? Theme.textMuted : Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.accentText
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
            onLinkActivated: link => {
                if (/^https?:\/\//.test(link))
                    Qt.openUrlExternally(link);
            }

            HoverHandler {
                enabled: body.hoveredLink !== ""
                cursorShape: Qt.PointingHandCursor
            }
        }
    }

    // ---------- Copy ----------
    Text {
        id: copy
        property bool done: false
        visible: !message.fromUser && !message.failed && message.content !== ""
        anchors {
            top: bubble.bottom
            topMargin: 4
            left: parent.left
            leftMargin: 4
        }
        text: done ? "\uf00c Copied" : "\uf0c5 Copy"
        color: copyMouse.containsMouse ? Theme.text : Theme.textMuted
        font.family: Theme.fontIcon
        font.pixelSize: Theme.fontSizeSmall

        MouseArea {
            id: copyMouse
            anchors.fill: parent
            anchors.margins: -4
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                Quickshell.clipboardText = message.content;
                copy.done = true;
                reset.restart();
            }
        }

        Timer {
            id: reset
            interval: 1500
            onTriggered: copy.done = false
        }
    }
}
