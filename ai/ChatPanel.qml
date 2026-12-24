// ChatPanel.qml
// Content of the AI menu: model, saved chats, new chat and settings on top, the
// messages, the chats or the settings in the middle, the input below.
//
// Keys: Enter sends, Shift+Enter starts a new line, Escape goes back or closes

import QtQuick
import qs
import qs.ai
import qs.config
import qs.settings.controls

Item {
    id: panel
    signal closeRequested()

    // ---------- Options ----------
    readonly property int padding: 16
    readonly property int maxInputHeight: 160

    // ---------- State ----------
    property string page: "messages"       // or "chats" or "settings"

    function toggle(name) {
        page = page === name ? "messages" : name;
    }

    function showMessages() {
        page = "messages";
        scroller.follow = true;
        scroller.toEnd();
        input.forceActiveFocus();
    }

    function goBack() {
        if (page !== "messages")
            page = "messages";
        else
            closeRequested();
    }

    function submit() {
        if (ChatService.send(input.text)) {
            input.text = "";
            showMessages();
        }
    }

    Component.onCompleted: {
        ChatService.refreshModels();
        input.text = ChatService.draft;
        input.cursorPosition = input.length;
        input.forceActiveFocus();
    }

    // ---------- Header ----------
    Item {
        id: header
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: panel.padding
        }
        height: 32

        SettingsButton {
            text: ChatService.modelLabel + (panel.page === "settings" ? " \u25b4" : " \u25be")
            onClicked: panel.toggle("settings")
        }

        Row {
            anchors.right: parent.right
            spacing: 6

            SettingsButton {
                text: "Chats"
                selected: panel.page === "chats"
                onClicked: panel.toggle("chats")
            }

            SettingsButton {
                text: "New chat"
                enabled: !ChatService.busy && ChatService.messages.count > 0
                onClicked: {
                    ChatService.openChat("");
                    panel.showMessages();
                }
            }

            SettingsButton {
                text: "\uf013"
                selected: panel.page === "settings"
                onClicked: panel.toggle("settings")
            }
        }
    }

    // ---------- Settings ----------
    Flickable {
        visible: panel.page === "settings"
        anchors {
            top: header.bottom
            topMargin: 14
            left: parent.left
            right: parent.right
            leftMargin: panel.padding
            rightMargin: panel.padding
            bottom: inputBar.top
            bottomMargin: 12
        }
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentHeight: settings.height

        Column {
            id: settings
            width: parent.width
            spacing: 12

            SettingsCard {
                title: "Usage"

                SettingsRow {
                    label: "Effort"
                    description: ChatService.isLocal
                        ? "Local models: Low answers directly, Medium and High think first."
                        : "Higher thinks longer and uses more of your Claude limits."

                    SettingsChoice {
                        options: ChatService.efforts
                        value: Config.ai.effort
                        onSelected: value => Config.ai.effort = value
                    }
                }
            }

            SettingsCard {
                title: "Model"

                ModelList {
                    width: parent.width
                    onPicked: panel.showMessages()
                }
            }
        }
    }

    // ---------- Saved Chats ----------
    ChatList {
        visible: panel.page === "chats"
        anchors {
            top: header.bottom
            topMargin: 14
            left: parent.left
            right: parent.right
            leftMargin: panel.padding
            rightMargin: panel.padding
            bottom: inputBar.top
            bottomMargin: 12
        }
        onPicked: panel.showMessages()
    }

    // ---------- Messages ----------
    Flickable {
        id: scroller
        // Stays at the end until the user scrolls up.
        property bool follow: true

        function toEnd() {
            if (follow)
                contentY = Math.max(0, contentHeight - height);
        }

        visible: panel.page === "messages"
        anchors {
            top: header.bottom
            topMargin: 14
            left: parent.left
            right: parent.right
            leftMargin: panel.padding
            rightMargin: panel.padding
            bottom: inputBar.top
            bottomMargin: 12
        }
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentHeight: conversation.height
        onContentHeightChanged: toEnd()
        onHeightChanged: toEnd()
        onMovementEnded: follow = atYEnd

        Column {
            id: conversation
            width: scroller.width
            spacing: 16

            Repeater {
                model: ChatService.messages

                ChatMessage {
                    required property var model
                    width: conversation.width
                    fromUser: model.role === "user"
                    failed: model.failed
                    content: model.content
                    placeholder: ChatService.thinking ? "Thinking…" : "Waiting for an answer…"
                }
            }
        }
    }

    // ---------- Empty Chat ----------
    Text {
        anchors.centerIn: scroller
        visible: scroller.visible && ChatService.messages.count === 0
        text: "Ask " + ChatService.modelLabel
        color: Theme.textMuted
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeLarge
    }

    // ---------- Input ----------
    Rectangle {
        id: inputBar
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: panel.padding
        }
        height: Math.max(48, inputArea.height + 24)
        radius: Theme.corner(24)
        color: Theme.surface

        Flickable {
            id: inputArea
            anchors {
                left: parent.left
                leftMargin: 20
                right: sendButton.left
                rightMargin: 10
                verticalCenter: parent.verticalCenter
            }
            height: Math.min(input.implicitHeight, panel.maxInputHeight)
            contentHeight: input.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            TextEdit {
                id: input
                width: inputArea.width
                height: Math.max(implicitHeight, inputArea.height)
                textFormat: TextEdit.PlainText
                wrapMode: TextEdit.Wrap
                selectByMouse: true
                color: Theme.text
                selectionColor: Theme.accent
                selectedTextColor: Theme.accentText
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeNormal
                onTextChanged: ChatService.draft = text

                // Keep the cursor in view.
                onCursorRectangleChanged: {
                    const top = cursorRectangle.y;
                    const bottom = top + cursorRectangle.height;
                    if (top < inputArea.contentY)
                        inputArea.contentY = top;
                    else if (bottom > inputArea.contentY + inputArea.height)
                        inputArea.contentY = bottom - inputArea.height;
                }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) {
                        panel.goBack();
                    } else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                            && !(event.modifiers & Qt.ShiftModifier)) {
                        panel.submit();
                    } else {
                        return;
                    }
                    event.accepted = true;
                }
            }

            Text {
                visible: input.text === ""
                text: "Message"
                color: Theme.textMuted
                font: input.font
            }
        }

        // ---------- Send or Stop ----------
        SettingsButton {
            id: sendButton
            anchors {
                right: parent.right
                rightMargin: 8
                bottom: parent.bottom
                bottomMargin: 8
            }
            text: ChatService.busy ? "\uf04d" : "\uf1d8"
            enabled: ChatService.busy || input.text.trim() !== ""
            onClicked: {
                if (ChatService.busy)
                    ChatService.stop();
                else
                    panel.submit();
                input.forceActiveFocus();
            }
        }
    }
}
