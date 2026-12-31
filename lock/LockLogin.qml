// LockLogin.qml
// Clock, picture and password field in the middle of the lock screen.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.config
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: login
    required property var auth
    required property string face       // picture of the user, may not exist

    // After too many wrong passwords: only the time left, or the root password
    readonly property var lockout: auth.lockout
    readonly property bool rootMode: auth.rootMode
    readonly property bool waiting: lockout.active && !rootMode
    // ---------- Properties ----------

    // ---------- Clock ----------
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    // ---------- Clock ----------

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
            text: TimeText.time(clock.date)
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
    // ---------- Clock ----------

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
        color: login.rootMode ? Theme.accent : Theme.surface

        Behavior on color {
            ColorAnimation { duration: Theme.animMed }
        }

        Text {
            visible: login.rootMode || picture.status !== Image.Ready
            anchors.centerIn: parent
            text: login.rootMode ? "\uf132" : "\uf007"
            color: login.rootMode ? Theme.accentText : Theme.accent
            font.family: Theme.fontIcon
            font.pixelSize: 72
        }

        Image {
            id: picture
            anchors.fill: parent
            visible: !login.rootMode
            source: login.face
            sourceSize: Qt.size(340, 340)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }
    // ---------- Picture ----------

    // ---------- Password ----------
    Rectangle {
        // ---------- Properties ----------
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
        border.width: login.auth.message || login.lockout.active ? 2 : 0
        border.color: login.auth.message || login.waiting ? Theme.error : Theme.accent
        opacity: login.auth.checking ? 0.6 : 1
        // ---------- Properties ----------

        // ---------- Placeholder ----------
        Text {
            anchors.centerIn: parent
            visible: input.text === ""
            text: login.auth.checking ? "Checking" : login.waiting ? "Locked"
                : login.rootMode ? "Root password" : "Password"
            color: Theme.textDim
            font.family: Theme.fontMono
            font.pixelSize: 16
        }
        // ---------- Placeholder ----------

        // ---------- Lock Icon ----------
        Text {
            visible: login.lockout.active
            anchors {
                left: parent.left
                leftMargin: 22
                verticalCenter: parent.verticalCenter
            }
            text: login.rootMode ? "\uf084" : "\uf023"
            color: login.rootMode ? Theme.accent : Theme.error
            font.family: Theme.fontIcon
            font.pixelSize: 18
        }
        // ---------- Lock Icon ----------

        // ---------- Time Left ----------
        Text {
            visible: login.waiting
            anchors {
                right: parent.right
                rightMargin: 22
                verticalCenter: parent.verticalCenter
            }
            text: login.lockout.timeLeft
            color: Theme.error
            font.family: Theme.fontMono
            font.pixelSize: 16
            font.weight: Font.Bold
        }
        // ---------- Time Left ----------

        // ---------- Input ----------
        TextInput {
            id: input
            anchors {
                fill: parent
                leftMargin: 60
                rightMargin: 60
            }
            focus: true
            clip: true
            enabled: !login.auth.checking && !login.waiting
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
            Keys.onEscapePressed: {
                if (text === "" && login.rootMode)
                    login.auth.setRootMode(false);
                else
                    clear();
            }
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
        // ---------- Input ----------

        // ---------- Submit ----------
        Rectangle {
            visible: !login.waiting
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
        // ---------- Submit ----------
    }
    // ---------- Password ----------

    // ---------- User or Problem ----------
    // Space for two lines, "The account is locked" is longer.
    Item {
        // ---------- Properties ----------
        id: note
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: button.visible ? 80 : 46
        // ---------- Properties ----------

        // ---------- Status Text ----------
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            text: {
                if (login.auth.message)
                    return login.auth.message;
                if (login.rootMode)
                    return "Ends the lockout";
                if (login.waiting)
                    return login.lockout.rootAllowed ? login.lockout.failures + " wrong passwords"
                        : "Too many wrong root passwords, please wait";
                return login.auth.notice || Quickshell.env("USER");
            }
            color: login.auth.message || login.waiting ? Theme.error
                : login.auth.notice && !login.rootMode ? Theme.accent : Theme.textDim
            font.family: Theme.fontMono
            font.pixelSize: 15
        }
        // ---------- Status Text ----------

        // ---------- Root Password ----------
        Rectangle {
            id: button
            visible: login.lockout.rootAllowed
            anchors {
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
            }
            width: label.width + 40
            height: 42
            radius: Theme.corner(height / 2)
            color: hover.hovered ? Theme.surfaceHi : login.rootMode ? "transparent" : Theme.surface
            opacity: login.auth.checking ? 0.6 : 1

            Behavior on color {
                ColorAnimation { duration: Theme.animMed }
            }

            Row {
                id: label
                anchors.centerIn: parent
                spacing: 10

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: login.rootMode ? "\uf060" : "\uf084"
                    color: login.rootMode ? Theme.textDim : Theme.accent
                    font.family: Theme.fontIcon
                    font.pixelSize: 15
                }

                Text {
                    text: login.rootMode ? "Back" : "Use root password"
                    color: login.rootMode ? Theme.textDim : Theme.text
                    font.family: Theme.fontMono
                    font.pixelSize: 15
                }
            }

            TapHandler {
                enabled: !login.auth.checking
                onTapped: login.auth.setRootMode(!login.rootMode)
            }
            HoverHandler {
                id: hover
                cursorShape: Qt.PointingHandCursor
            }
        }
        // ---------- Root Password ----------
    }
    // ---------- User or Problem ----------
}
