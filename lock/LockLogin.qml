// LockLogin.qml
// Clock, picture and password field in the middle of the lock screen.

import QtQuick
import Quickshell
import Quickshell.Widgets
import qs

Item {
    id: login
    required property var auth
    required property string face       // picture of the user, may not exist

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // ---------- Clock ----------
    Column {
        anchors {
            top: parent.top
            topMargin: 14
            horizontalCenter: parent.horizontalCenter
        }
        spacing: 2

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: Theme.accent
            font.family: Theme.fontMono
            font.pixelSize: 116
            font.weight: Font.Bold
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: clock.date.toLocaleDateString(Qt.locale("en_US"), "dddd, d MMMM")
            color: Theme.text
            font.family: Theme.fontMono
            font.pixelSize: 20
        }
    }

    // ---------- Picture ----------
    ClippingRectangle {
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: field.top
            bottomMargin: 36
        }
        width: 170
        height: 170
        radius: Theme.corner(width / 2)
        color: Theme.surface

        Text {
            visible: picture.status !== Image.Ready
            anchors.centerIn: parent
            text: "\uf007"
            color: Theme.accent
            font.family: Theme.fontIcon
            font.pixelSize: 72
        }

        Image {
            id: picture
            anchors.fill: parent
            source: login.face
            sourceSize: Qt.size(340, 340)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }

    // ---------- Password ----------
    Rectangle {
        id: field
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: note.top
            bottomMargin: 14
        }
        width: 340
        height: 56
        radius: Theme.corner(height / 2)
        color: Theme.surface
        border.width: login.auth.message ? 2 : 0
        border.color: Theme.error
        opacity: login.auth.checking ? 0.6 : 1

        Text {
            anchors.centerIn: parent
            visible: input.text === ""
            text: login.auth.checking ? "Checking" : "Password"
            color: Theme.textDim
            font.family: Theme.fontMono
            font.pixelSize: 16
        }

        TextInput {
            id: input
            anchors {
                fill: parent
                leftMargin: 60
                rightMargin: 60
            }
            focus: true
            clip: true
            enabled: !login.auth.checking
            echoMode: TextInput.Password
            passwordCharacter: "\u25cf"
            passwordMaskDelay: 0
            cursorVisible: false
            cursorDelegate: Item {}
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.text
            font.family: Theme.fontMono
            font.pixelSize: 16
            font.letterSpacing: 4

            onTextChanged: login.auth.password = text
            onAccepted: login.auth.submit()
            Keys.onEscapePressed: clear()
            // Disabled while checking, which takes the focus away.
            onEnabledChanged: {
                if (enabled)
                    forceActiveFocus();
            }
            Component.onCompleted: forceActiveFocus()

            Connections {
                target: login.auth
                function onPasswordChanged() {
                    if (input.text !== login.auth.password)
                        input.text = login.auth.password;
                }
            }
        }

        // ---------- Submit ----------
        Rectangle {
            anchors {
                right: parent.right
                rightMargin: 8
                verticalCenter: parent.verticalCenter
            }
            width: 40
            height: 40
            radius: Theme.corner(20)
            color: input.text === "" ? Theme.surfaceHi : Theme.accent

            Behavior on color {
                ColorAnimation { duration: Theme.animMed }
            }

            Text {
                anchors.centerIn: parent
                text: "\uf061"
                color: input.text === "" ? Theme.textMuted : Theme.accentText
                font.family: Theme.fontIcon
                font.pixelSize: 16
            }

            TapHandler {
                onTapped: login.auth.submit()
            }
            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }
        }
    }

    // ---------- User or Problem ----------
    // Space for two lines, "The account is locked" is longer.
    Item {
        id: note
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 46

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            text: login.auth.message || Quickshell.env("USER")
            color: login.auth.message ? Theme.error : Theme.textDim
            font.family: Theme.fontMono
            font.pixelSize: 15
        }
    }
}
