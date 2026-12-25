// NotificationCard.qml
// A single notification, used as a popup and in the center. Independent of the
// service: time text and expiry are handled from outside. "grouped" is the look
// inside a NotificationGroup, which already shows the app.
//
//   Click on a popup   -> opened(), it moves to the center
//   Click in the center -> default action of the app, then close
//   Click on a button  -> that action, then close
//   Click on the x     -> just close

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs
import qs.notifications

Rectangle {
    id: card

    // ---------- Interface ----------
    required property var notif
    property string timeText: ""
    property int defaultTimeout: 5000   // ms, if the app does not set one
    property bool autoExpire: false     // true = emits expired() after its timeout
    property bool grouped: false
    signal expired()
    signal opened()
    signal typingStarted()

    // ---------- Derived Values ----------
    readonly property int padding: grouped ? 12 : 16
    readonly property bool canReply: notif?.hasInlineReply ?? false
    readonly property string file: NotificationInfo.path(notif)
    readonly property bool critical: !!notif && notif.urgency === NotificationUrgency.Critical
    // Critical notifications and those with timeout 0 stay visible.
    readonly property bool sticky: critical || (!!notif && notif.expireTimeout === 0)
    readonly property var allActions: notif ? [...notif.actions] : []
    readonly property var defaultAction:
        allActions.find(action => action.identifier === "default") ?? null
    readonly property var buttons:
        allActions.filter(action => action.identifier !== "default" && action.text !== "")

    implicitWidth: 380
    implicitHeight: content.implicitHeight + padding * 2
    radius: Theme.corner(24)
    color: Theme.bg

    // ---------- Text ----------
    // Strip images from the text so no app can load remote content.
    function cleanBody(body) {
        return body.replace(/<img[^>]*>/gi, "").trim().replace(/\n/g, "<br>");
    }

    function openLink(link) {
        if (/^(https?|mailto):/i.test(link))
            Qt.openUrlExternally(link);
    }

    // ---------- Actions ----------
    function run(action, fromCard = false) {
        const target = card.notif;
        if (!target)
            return;
        if (action)
            action.invoke();
        // A copy has no action left, but its app can still be shown.
        else if (target.kept && fromCard)
            NotificationInfo.focusApp(target);
        if (!action || !target.resident)
            target.dismiss();
    }

    // Saves a picture that was sent as data, then calls done(path) or done("").
    function savePicture(path, done) {
        const sent = /^image:\/\/(?!icon\/)/.test(card.notif?.image ?? "");
        if (!sent || pictureImage.status !== Image.Ready
                || !pictureImage.grabToImage(result => done(result.saveToFile(path) ? path : "")))
            done("");
    }

    function sendReply() {
        if (reply.text.trim() !== "")
            card.notif.sendInlineReply(reply.text.trim());
    }

    // ---------- Expiry ----------
    HoverHandler {
        id: hover
    }

    Timer {
        interval: card.notif && card.notif.expireTimeout > 0
            ? card.notif.expireTimeout : card.defaultTimeout
        running: card.autoExpire && !card.sticky && !hover.hovered
        onTriggered: card.expired()
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: card.grouped ? card.run(card.defaultAction, true) : card.opened()
    }

    // ---------- App Icon ----------
    Rectangle {
        id: badge
        visible: !card.grouped
        anchors {
            top: parent.top
            left: parent.left
            margins: card.padding
        }
        width: 40
        height: 40
        radius: Theme.corner(20)
        color: card.critical ? Theme.error : Theme.surfaceHi

        IconImage {
            id: badgeIcon
            anchors.centerIn: parent
            width: 24
            height: 24
            source: NotificationInfo.icon(card.notif)
            visible: status === Image.Ready
        }

        // Fallback without an icon: bell.
        Text {
            anchors.centerIn: parent
            visible: !badgeIcon.visible
            text: "\uf0f3"
            color: card.critical ? Theme.bg : Theme.accent
            font.family: Theme.fontIcon
            font.pixelSize: Theme.fontSizeXL
        }
    }

    // ---------- Content ----------
    Column {
        id: content
        anchors {
            top: parent.top
            left: card.grouped ? parent.left : badge.right
            right: parent.right
            margins: card.padding
            leftMargin: card.grouped ? 16 : 12
        }
        spacing: 4

        // ---------- Header ----------
        Item {
            width: parent.width
            height: 20

            Text {
                anchors {
                    left: parent.left
                    right: closeButton.left
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
                text: [card.notif && !card.grouped ? card.notif.appName || "Notification" : "", card.timeText]
                    .filter(part => part !== "").join(" · ")
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: card.critical ? Theme.error : Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
            }

            // ---------- Close Button ----------
            Rectangle {
                id: closeButton
                anchors {
                    right: parent.right
                    rightMargin: -4
                    verticalCenter: parent.verticalCenter
                }
                width: 24
                height: 24
                radius: Theme.corner(12)
                color: closeMouse.containsMouse ? Theme.accent : Theme.surfaceHi
                opacity: hover.hovered ? 1 : 0

                Behavior on opacity {
                    NumberAnimation { duration: Theme.animMed }
                }
                Behavior on color {
                    ColorAnimation { duration: Theme.animMed }
                }

                Text {
                    anchors.centerIn: parent
                    text: "\uf00d"
                    color: closeMouse.containsMouse ? Theme.accentText : Theme.text
                    font.family: Theme.fontIcon
                    font.pixelSize: Theme.fontSizeSmall
                }

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.run(null)
                }
            }
        }

        // ---------- Text and Preview Image ----------
        Item {
            width: parent.width
            implicitHeight: Math.max(texts.implicitHeight, picture.visible ? picture.height : 0)

            Column {
                id: texts
                anchors {
                    left: parent.left
                    right: picture.visible ? picture.left : parent.right
                    rightMargin: picture.visible ? 12 : 0
                }
                spacing: 4

                Text {
                    width: parent.width
                    visible: text !== ""
                    text: card.notif ? card.notif.summary : ""
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeLarge
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    text: card.notif ? card.cleanBody(card.notif.body) : ""
                    textFormat: Text.StyledText
                    wrapMode: Text.Wrap
                    maximumLineCount: 5
                    elide: Text.ElideRight
                    color: Theme.textDim
                    linkColor: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeNormal
                    onLinkActivated: link => card.openLink(link)
                }
            }

            // Only visible once the image has actually loaded.
            ClippingRectangle {
                id: picture
                anchors.right: parent.right
                width: 56
                height: 56
                radius: Theme.corner(16)
                color: "transparent"
                visible: pictureImage.status === Image.Ready

                Image {
                    id: pictureImage
                    anchors.fill: parent
                    source: card.notif ? NotificationInfo.image(card.notif.image) : ""
                    sourceSize: Qt.size(112, 112)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }
        }

        // ---------- Action Buttons ----------
        Flow {
            width: parent.width
            topPadding: 6
            spacing: 8
            visible: card.buttons.length > 0 || card.file !== "" || (card.canReply && !card.grouped)

            Repeater {
                model: card.buttons

                NotificationButton {
                    maxWidth: content.width
                    required property var modelData
                    text: modelData.text
                    onClicked: card.run(modelData)
                }
            }

            NotificationButton {
                visible: card.file !== ""
                text: "Show in folder"
                onClicked: NotificationInfo.showInFolder(card.file)
            }

            // A popup cannot take the keyboard, the center can.
            NotificationButton {
                visible: card.canReply && !card.grouped
                text: "Reply"
                onClicked: NotificationService.centerRequested()
            }
        }

        // ---------- Reply ----------
        Item {
            visible: card.canReply && card.grouped
            width: parent.width
            height: 44

            Rectangle {
                anchors {
                    left: parent.left
                    right: sendButton.left
                    rightMargin: 8
                    bottom: parent.bottom
                }
                height: 36
                radius: Theme.corner(height / 2)
                color: Theme.bg
                border.width: 1
                border.color: reply.activeFocus ? Theme.accent : Theme.border

                TextInput {
                    id: reply
                    anchors {
                        fill: parent
                        leftMargin: 14
                        rightMargin: 14
                    }
                    verticalAlignment: Text.AlignVCenter
                    clip: true
                    color: Theme.text
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.accentText
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeNormal
                    onAccepted: card.sendReply()

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        visible: reply.text === ""
                        text: card.notif?.inlineReplyPlaceholder || "Reply"
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Theme.textMuted
                        font: reply.font
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.IBeamCursor
                        onPressed: mouse => {
                            card.typingStarted();
                            reply.forceActiveFocus();
                            mouse.accepted = false;
                        }
                    }
                }
            }

            NotificationButton {
                id: sendButton
                anchors {
                    right: parent.right
                    bottom: parent.bottom
                }
                height: 36
                text: "Send"
                onClicked: card.sendReply()
            }
        }
    }
}
