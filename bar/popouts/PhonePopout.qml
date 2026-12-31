// PhonePopout.qml
// The phone as a small phone: its signal, charge, music and notifications, which
// can be answered, and below them what can be done with it. Files, links and text can be dropped anywhere on it.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.config
import qs.bar
import qs.bar.popouts
import qs.settings.controls
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: page
    signal closeRequested()
    // The notification that is answered, null for none
    property var replyTo: null
    readonly property bool usesTab: replyTo !== null        // the bar gives it the keyboard
    // Also while writing and a moment after a drop, so that the answer is seen
    readonly property bool keepOpen: target.containsDrag || PhoneStore.message !== ""
        || replyTo !== null && answer.text !== ""
    // ---------- Properties ----------

    // ---------- Send ----------
    function send() {
        if (answer.text.trim() === "")
            return;
        PhoneStore.reply(replyTo.replyId, answer.text);
        replyTo = null;
        answer.text = "";
    }
    // ---------- Send ----------

    // ---------- Properties ----------
    width: 360
    implicitHeight: screen.implicitHeight + 32
    // ---------- Properties ----------

    // ---------- Clock ----------
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    // ---------- Clock ----------

    // ---------- Window Search Timer ----------
    // The window can be closed any time, so it is looked for while the panel is open.
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: PhoneStore.checkMirror()
    }
    // ---------- Window Search Timer ----------

    // ---------- Target ----------
    DropArea {
        id: target
        anchors.fill: parent
        enabled: PhoneStore.reachable
        onDropped: drop => PhoneStore.sendDrop(drop.urls, drop.text)
    }
    // ---------- Target ----------

    // ---------- Device ----------
    Rectangle {
        anchors.fill: parent
        radius: Theme.corner(42)
        color: "transparent"
        border.width: 2
        border.color: target.containsDrag ? Theme.accent : Theme.border
    }

    Column {
        // ---------- Properties ----------
        id: screen
        x: 16
        y: 16
        width: parent.width - 32
        spacing: 14
        // ---------- Properties ----------

        // ---------- Status Bar ----------
        Item {
            width: parent.width
            height: 16

            BarText {
                x: 8
                width: parent.width / 2 - 46
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                text: TimeText.time(clock.date)
                color: Theme.textMuted
                font.pixelSize: Theme.fontSizeNormal
            }

            Rectangle {
                anchors.centerIn: parent
                width: 60
                height: 14
                radius: height / 2
                color: "black"
            }

            Row {
                anchors {
                    right: parent.right
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
                visible: PhoneStore.reachable
                spacing: 6

                // ---------- Signal ----------
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: PhoneStore.signalStrength >= 0
                    spacing: 1

                    Repeater {
                        model: 4

                        Rectangle {
                            required property int index
                            anchors.bottom: parent.bottom
                            width: 2
                            height: 3 + 2 * index
                            color: index < PhoneStore.signalStrength ? Theme.textMuted : Theme.border
                        }
                    }
                }

                BarText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: PhoneStore.charge >= 0
                    text: (PhoneStore.charging ? "\uf0e7" : "") + PhoneStore.charge + " %"
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeNormal
                }
                // ---------- Signal ----------
            }
        }
        // ---------- Status Bar ----------

        // ---------- Clock ----------
        Column {
            width: parent.width
            topPadding: 8

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: TimeText.time(clock.date)
                color: Theme.text
                font.family: Theme.fontMono
                font.pixelSize: 48
                font.weight: Font.Light
            }

            SettingsText {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: !PhoneStore.paired ? "No phone paired"
                    : PhoneStore.reachable && PhoneStore.network
                        ? PhoneStore.name + " · " + PhoneStore.network : PhoneStore.name
                color: Theme.textMuted
                font.pixelSize: Theme.fontSizeNormal
            }
        }
        // ---------- Clock ----------

        // ---------- Not There ----------
        Column {
            visible: !PhoneStore.reachable
            width: parent.width
            topPadding: 20
            bottomPadding: 20
            spacing: 12

            SettingsText {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: PhoneStore.paired
                    ? "Not reachable. It has to be in the same network, with the KDE Connect app."
                    : "Install KDE Connect on the phone and pair the two."
                color: Theme.textMuted
            }

            SettingsButton {
                anchors.horizontalCenter: parent.horizontalCenter
                text: PhoneStore.paired ? "Search again" : "Pair a phone"
                onClicked: {
                    if (PhoneStore.paired) {
                        PhoneStore.search();
                    } else {
                        page.closeRequested();
                        Quickshell.execDetached(["kdeconnect-app"]);
                    }
                }
            }
        }
        // ---------- Not There ----------

        // ---------- Music ----------
        Rectangle {
            // ---------- Properties ----------
            visible: PhoneStore.reachable && PhoneStore.media !== null
            width: parent.width
            height: music.implicitHeight + 24
            radius: Theme.corner(14)
            color: Theme.surface
            // ---------- Properties ----------

            // ---------- Music ----------
            Column {
                id: music
                x: 14
                y: 12
                width: parent.width - 28
                spacing: 6

                SettingsText {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: PhoneStore.media?.title || PhoneStore.media?.player || ""
                    font.weight: Font.DemiBold
                    font.pixelSize: Theme.fontSizeLarge
                }

                SettingsText {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    visible: text !== ""
                    text: PhoneStore.media?.artist ?? ""
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeNormal
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 16

                    ToolButton {
                        icon: "\uf048"
                        width: 54
                        height: 46
                        base: Theme.surfaceHi
                        onClicked: PhoneStore.control("Previous")
                    }

                    ToolButton {
                        icon: PhoneStore.media?.playing ? "\uf04c" : "\uf04b"
                        width: 54
                        height: 46
                        base: Theme.surfaceHi
                        onClicked: PhoneStore.control("PlayPause")
                    }

                    ToolButton {
                        icon: "\uf051"
                        width: 54
                        height: 46
                        base: Theme.surfaceHi
                        onClicked: PhoneStore.control("Next")
                    }
                }
            }
            // ---------- Music ----------
        }
        // ---------- Music ----------

        // ---------- Notifications ----------
        SettingsText {
            visible: PhoneStore.reachable && PhoneStore.notifications.length === 0
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            topPadding: 24
            bottomPadding: 24
            text: "No notifications"
            color: Theme.textMuted
        }

        ListView {
            // ---------- Properties ----------
            visible: PhoneStore.reachable && count > 0
            width: parent.width
            height: Math.min(contentHeight, PhoneStore.media ? 200 : 310)
            spacing: 6
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: PhoneStore.notifications
            // ---------- Properties ----------

            // ---------- Card ----------
            delegate: Rectangle {
                // ---------- Properties ----------
                id: card
                required property var modelData
                width: ListView.view.width
                height: lines.implicitHeight + 22
                radius: Theme.corner(14)
                color: Theme.surface
                // ---------- Properties ----------

                // ---------- Over ----------
                HoverHandler {
                    id: over
                }
                // ---------- Over ----------

                // ---------- Picture ----------
                Image {
                    id: picture
                    x: 14
                    y: 14
                    width: 26
                    height: 26
                    sourceSize: Qt.size(52, 52)
                    source: card.modelData.icon ? "file://" + card.modelData.icon : ""
                    visible: status === Image.Ready
                }
                // ---------- Picture ----------

                // ---------- Bell Icon ----------
                BarText {
                    visible: !picture.visible
                    x: 14
                    y: 14
                    width: 26
                    horizontalAlignment: Text.AlignHCenter
                    text: "\uf0f3"
                    color: Theme.accent
                }
                // ---------- Bell Icon ----------

                // ---------- Lines ----------
                Column {
                    id: lines
                    x: 52
                    y: 11
                    width: parent.width - x - 14

                    SettingsText {
                        width: parent.width - 16
                        elide: Text.ElideRight
                        text: card.modelData.app
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeNormal
                    }

                    SettingsText {
                        width: parent.width
                        elide: Text.ElideRight
                        visible: text !== ""
                        text: card.modelData.title
                        font.weight: Font.DemiBold
                        font.pixelSize: Theme.fontSizeLarge
                    }

                    SettingsText {
                        width: parent.width
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        visible: text !== ""
                        text: card.modelData.text
                        color: Theme.textDim
                        rightPadding: card.modelData.replyId ? 16 : 0
                        font.pixelSize: Theme.fontSizeNormal
                    }
                }
                // ---------- Lines ----------

                // ---------- Reply ----------
                BarText {
                    visible: card.modelData.replyId !== ""
                    anchors {
                        right: parent.right
                        rightMargin: 10
                        bottom: parent.bottom
                        bottomMargin: 8
                    }
                    text: "\uf112"
                    color: answerArea.containsMouse ? Theme.accent : Theme.textMuted

                    MouseArea {
                        id: answerArea
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            page.replyTo = card.modelData;
                            answer.forceActiveFocus();
                        }
                    }
                }
                // ---------- Reply ----------

                // ---------- Dismiss ----------
                BarText {
                    visible: over.hovered && card.modelData.dismissable
                    anchors {
                        right: parent.right
                        rightMargin: 10
                        top: parent.top
                        topMargin: 8
                    }
                    text: "\uf00d"
                    color: cross.containsMouse ? Theme.error : Theme.textMuted

                    MouseArea {
                        id: cross
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: PhoneStore.dismiss(card.modelData.id)
                    }
                }
                // ---------- Dismiss ----------
            }
            // ---------- Card ----------
        }
        // ---------- Notifications ----------

        // ---------- Answer ----------
        Rectangle {
            visible: PhoneStore.reachable && page.replyTo !== null
            width: parent.width
            height: 44
            radius: Theme.corner(height / 2)
            color: Theme.surfaceHi

            TextInput {
                id: answer
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 34
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                color: Theme.text
                selectionColor: Theme.accent
                selectedTextColor: Theme.accentText
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeNormal
                onAccepted: page.send()
                Keys.onEscapePressed: {
                    page.replyTo = null;
                    text = "";
                }

                SettingsText {
                    visible: answer.text === ""
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    elide: Text.ElideRight
                    text: "Reply to " + (page.replyTo?.title || page.replyTo?.app || "")
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeNormal
                }
            }

            BarText {
                anchors {
                    right: parent.right
                    rightMargin: 14
                    verticalCenter: parent.verticalCenter
                }
                text: "\uf1d8"
                color: sendArea.containsMouse ? Theme.accent : Theme.textMuted

                MouseArea {
                    id: sendArea
                    anchors.fill: parent
                    anchors.margins: -8
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: page.send()
                }
            }
        }
        // ---------- Answer ----------

        // ---------- Drop ----------
        Rectangle {
            visible: PhoneStore.reachable
            width: parent.width
            height: 72
            radius: Theme.corner(16)
            color: target.containsDrag ? Theme.surfaceHi : "transparent"
            border.width: 1
            border.color: target.containsDrag ? Theme.accent : Theme.border

            SettingsText {
                anchors.centerIn: parent
                text: PhoneStore.message || (target.containsDrag ? "Let go to send"
                    : mirrorButton.hovered
                    ? (PhoneStore.mirroring ? "Stop mirroring" : "Mirror in its own window")
                    : clipboardButton.hovered ? "Send clipboard"
                    : fileButton.hovered ? "Choose files to send"
                    : browseButton.hovered ? "Open the files of the phone"
                    : messagesButton.hovered ? "Text messages (SMS)" : "Drop files here")
                color: PhoneStore.message ? Theme.accent : Theme.textMuted
                font.pixelSize: Theme.fontSizeNormal
            }
        }
        // ---------- Drop ----------

        // ---------- Dock ----------
        Rectangle {
            // ---------- Properties ----------
            visible: PhoneStore.reachable
            width: parent.width
            height: 64
            radius: Theme.corner(height / 2)
            color: Theme.surface
            // ---------- Properties ----------

            // ---------- Mirror Button ----------
            Row {
                // ---------- Properties ----------
                anchors.centerIn: parent
                spacing: 5
                // ---------- Properties ----------

                // ---------- Mirror Button ----------
                ToolButton {
                    id: mirrorButton
                    visible: PhoneStore.canMirror
                    icon: "\uf108"
                    width: 48
                    height: 46
                    base: Theme.surfaceHi
                    hoverColor: Theme.accent
                    hoverInk: Theme.accentText
                    selected: PhoneStore.mirroring
                    onClicked: {
                        if (PhoneStore.mirroring) {
                            PhoneStore.stopMirror();
                        } else {
                            page.closeRequested();
                            PhoneStore.mirror();
                        }
                    }
                }
                // ---------- Mirror Button ----------

                // ---------- Clipboard Button ----------
                ToolButton {
                    id: clipboardButton
                    icon: "\uf0ea"
                    width: 48
                    height: 46
                    base: Theme.surfaceHi
                    hoverColor: Theme.accent
                    hoverInk: Theme.accentText
                    onClicked: PhoneStore.sendClipboard()
                }
                // ---------- Clipboard Button ----------

                // ---------- File Button ----------
                ToolButton {
                    id: fileButton
                    visible: PhoneStore.picker
                    icon: "\uf15b"
                    width: 48
                    height: 46
                    base: Theme.surfaceHi
                    hoverColor: Theme.accent
                    hoverInk: Theme.accentText
                    onClicked: {
                        page.closeRequested();
                        PhoneStore.chooseFiles();
                    }
                }
                // ---------- File Button ----------

                // ---------- Browse Button ----------
                ToolButton {
                    id: browseButton
                    icon: "\uf07c"
                    width: 48
                    height: 46
                    base: Theme.surfaceHi
                    hoverColor: Theme.accent
                    hoverInk: Theme.accentText
                    onClicked: {
                        page.closeRequested();
                        PhoneStore.browse();
                    }
                }
                // ---------- Browse Button ----------

                // ---------- Messages Button ----------
                ToolButton {
                    id: messagesButton
                    icon: "\uf075"
                    width: 48
                    height: 46
                    base: Theme.surfaceHi
                    hoverColor: Theme.accent
                    hoverInk: Theme.accentText
                    onClicked: {
                        page.closeRequested();
                        PhoneStore.openMessages();
                    }
                }
                // ---------- Messages Button ----------
            }
            // ---------- Mirror Button ----------
        }
        // ---------- Dock ----------
    }
    // ---------- Device ----------
}
