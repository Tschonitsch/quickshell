// NotificationCard.qml
// A single notification, used as a popup and in the center. Independent of the
// service: time text and expiry are handled from outside. "grouped" is the look
// inside a NotificationGroup, which already shows the app.
//
//   Click on a popup   -> opened(), it moves to the center
//   Click in the center -> show the app, the notification stays
//   Click on a button  -> that action, then close
//   Click on the x     -> just close
// In the center the x is a strip at the right edge, which widens under the mouse.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs
import qs.notifications
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: card
    // ---------- Properties ----------

    // ---------- Interface ----------
    required property var notif
    property string timeText: ""
    property int defaultTimeout: 5000   // ms, if the app does not set one
    property bool autoExpire: false     // true = emits expired() after its timeout
    property bool grouped: false
    property bool opensGroup: false     // a click emits opened() instead
    property bool ownStrip: true        // false if the group around it has the strip
    signal expired()
    signal opened()
    signal typingStarted()
    // ---------- Interface ----------

    // ---------- Derived Values ----------
    readonly property int padding: grouped ? 12 : 16
    readonly property bool canReply: notif?.hasInlineReply ?? false
    readonly property string file: NotificationInfo.path(notif)
    readonly property bool critical: !!notif && notif.urgency === NotificationUrgency.Critical
    // Critical notifications and those with timeout 0 stay visible.
    readonly property bool sticky: critical || (!!notif && notif.expireTimeout === 0)
    readonly property var allActions: notif ? [...notif.actions] : []
    readonly property var buttons:
        allActions.filter(action => action.identifier !== "default" && action.text !== "")

    implicitWidth: 380
    implicitHeight: content.implicitHeight + padding * 2
    radius: Theme.corner(24)
    color: Theme.bg
    // ---------- Derived Values ----------

    // ---------- Text ----------
    // Strip images from the text so no app can load remote content.
    function cleanBody(body) {
        return body.replace(/<img[^>]*>/gi, "").trim().replace(/\n/g, "<br>");
    }

    function openLink(link) {
        if (/^(https?|mailto):/i.test(link))
            Qt.openUrlExternally(link);
    }
    // ---------- Text ----------

    // ---------- Actions ----------
    function run(action) {
        const target = card.notif;
        if (!target)
            return;
        if (action)
            action.invoke();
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
    // ---------- Actions ----------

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
        // Only the x removes. The default action of the app is not invoked, since
        // that would close the notification as well.
        onClicked: {
            if (!card.grouped || card.opensGroup)
                card.opened();
            else if (card.notif)
                NotificationInfo.focusApp(card.notif);
        }
    }
    // ---------- Expiry ----------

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
    // ---------- App Icon ----------

    // ---------- Content ----------
    Column {
        // ---------- Properties ----------
        id: content
        anchors {
            top: parent.top
            left: card.grouped ? parent.left : badge.right
            right: parent.right
            margins: card.padding
            leftMargin: card.grouped ? 16 : 12
            rightMargin: !card.grouped ? card.padding : card.opensGroup ? 12 : 52    // room for the strip
        }
        spacing: 4
        // ---------- Properties ----------

        // ---------- Header ----------
        Item {
            width: parent.width
            height: 20

            Text {
                anchors {
                    left: parent.left
                    right: card.grouped ? parent.right : closeButton.left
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
                visible: !card.grouped
                anchors {
                    right: parent.right
                    rightMargin: -4
                    verticalCenter: parent.verticalCenter
                }
                width: 24
                height: 24
                radius: Theme.corner(12)
                color: closeMouse.containsMouse ? Theme.hovered(Theme.surfaceHi) : Theme.surfaceHi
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
                    color: Theme.text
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
            // ---------- Close Button ----------
        }
        // ---------- Header ----------

        // ---------- Text and Preview Image ----------
        Item {
            // ---------- Properties ----------
            width: parent.width
            implicitHeight: Math.max(texts.implicitHeight, picture.visible ? picture.height : 0)
            // ---------- Properties ----------

            // ---------- Texts ----------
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
            // ---------- Texts ----------

            // ---------- Picture ----------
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
            // ---------- Picture ----------
        }
        // ---------- Text and Preview Image ----------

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
        // ---------- Action Buttons ----------

        // ---------- Reply ----------
        Item {
            // ---------- Properties ----------
            visible: card.canReply && card.grouped
            width: parent.width
            height: 44
            // ---------- Properties ----------

            // ---------- Reply Field ----------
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
            // ---------- Reply Field ----------

            // ---------- Send Button ----------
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
            // ---------- Send Button ----------
        }
        // ---------- Reply ----------
    }
    // ---------- Content ----------

    // ---------- Remove Strip ----------
    // Last, so it is above the area that opens the notification.
    RemoveStrip {
        visible: card.grouped && !card.opensGroup && card.ownStrip
        anchors {
            top: parent.top
            bottom: parent.bottom
            right: parent.right
        }
        wide: hover.hovered
        corner: card.radius
        onClicked: card.run(null)
    }
    // ---------- Remove Strip ----------
}
