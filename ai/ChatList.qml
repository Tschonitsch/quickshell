// ChatList.qml
// All saved chats, newest first. A click opens one, the bin deletes it after a
// second click, the terminal continues a chat with Claude in Claude Code.

import QtQuick
import qs
import qs.ai
import qs.settings.controls

Item {
    id: list
    signal picked()

    // ---------- Texts ----------
    function when(time) {
        const date = new Date(time);
        const days = Math.round((new Date().setHours(0, 0, 0, 0) - new Date(time).setHours(0, 0, 0, 0)) / 86400000);
        const names = Qt.locale("en_US");
        return days === 0 ? "Today, " + Qt.formatTime(date, "HH:mm")
            : days === 1 ? "Yesterday, " + Qt.formatTime(date, "HH:mm")
            : names.toString(date, "d MMMM yyyy");
    }

    // ---------- Chats ----------
    ListView {
        id: rows
        anchors.fill: parent
        clip: true
        spacing: 6
        boundsBehavior: Flickable.StopAtBounds
        model: ChatStore.chats

        delegate: Rectangle {
            id: chat
            required property var modelData
            readonly property bool current: modelData.id === ChatStore.currentId
            property bool asking: false     // really delete?

            width: rows.width
            height: 60
            radius: Theme.corner(20)
            color: current || mouse.containsMouse ? Theme.surfaceHi : Theme.surface
            opacity: ChatService.busy && !current ? 0.5 : 1

            Rectangle {
                visible: chat.current
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                width: 4
                height: 24
                radius: 2
                color: Theme.accent
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (ChatService.openChat(chat.modelData.id))
                        list.picked();
                }
            }

            Column {
                anchors {
                    left: parent.left
                    leftMargin: 24
                    right: actions.left
                    rightMargin: 12
                    verticalCenter: parent.verticalCenter
                }
                spacing: 3

                SettingsText {
                    width: parent.width
                    elide: Text.ElideRight
                    text: chat.modelData.title
                }

                SettingsText {
                    text: list.when(chat.modelData.updated)
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }
            }

            // ---------- Terminal and Delete ----------
            Row {
                id: actions
                anchors {
                    right: parent.right
                    rightMargin: 14
                    verticalCenter: parent.verticalCenter
                }
                spacing: 6

                SettingsButton {
                    visible: !!chat.modelData.session && !chat.asking
                    enabled: !ChatService.busy
                    text: "\uf120"
                    onClicked: ChatService.openInTerminal(chat.modelData.id)
                }

                SettingsButton {
                    enabled: !ChatService.busy
                    text: chat.asking ? "Really delete?" : "\uf1f8"
                    onClicked: {
                        if (chat.asking) {
                            ChatService.deleteChat(chat.modelData.id);
                        } else {
                            chat.asking = true;
                            reset.restart();
                        }
                    }
                }
            }

            Timer {
                id: reset
                interval: 3000
                onTriggered: chat.asking = false
            }
        }
    }

    // ---------- Nothing Here or Problem ----------
    SettingsText {
        anchors.centerIn: parent
        width: Math.min(implicitWidth, parent.width)
        wrapMode: Text.Wrap
        visible: rows.count === 0 || ChatStore.error !== ""
        text: ChatStore.error || "No chats yet"
        color: Theme.textMuted
    }
}
