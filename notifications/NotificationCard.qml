// NotificationCard.qml
// A single notification, used as a popup and in the center. Independent of the
// service: time text and expiry are handled from outside.
//
//   Click on the card  -> default action of the app, then close
//   Click on a button  -> that action, then close
//   Click on the x     -> just close

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs
import qs.launcher

Rectangle {
    id: card

    // ---------- Interface ----------
    required property var notif
    property string timeText: ""
    property int defaultTimeout: 5000   // ms, if the app does not set one
    property bool autoExpire: false     // true = emits expired() after its timeout
    signal expired()

    // ---------- Derived Values ----------
    readonly property int padding: 16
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

    // ---------- Images and Icons ----------
    // Quickshell also wraps file paths as image://icon/<path>. The icon provider
    // cannot load those, so the prefix is removed first.
    function resolveImage(source) {
        if (!source)
            return "";
        const name = source.replace(/^image:\/\/icon\//, "");
        if (name.startsWith("data:") || name.includes("://"))
            return name;
        return IconIndex.source(name);
    }

    readonly property string appIcon: {
        if (!notif)
            return "";
        const direct = resolveImage(notif.appIcon);
        if (direct !== "")
            return direct;
        // No icon sent along: look up the one of the matching app.
        const app = DesktopEntries.heuristicLookup(notif.desktopEntry || notif.appName);
        return app ? IconIndex.source(app.icon) : "";
    }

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
    function run(action) {
        const target = card.notif;
        if (!target)
            return;
        if (action)
            action.invoke();
        if (!action || !target.resident)
            target.dismiss();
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
        onClicked: card.run(card.defaultAction)
    }

    // ---------- App Icon ----------
    Rectangle {
        id: badge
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
            source: card.appIcon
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
            left: badge.right
            right: parent.right
            margins: card.padding
            leftMargin: 12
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
                text: [card.notif ? card.notif.appName || "Notification" : "", card.timeText]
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
                    source: card.notif ? card.resolveImage(card.notif.image) : ""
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
            visible: card.buttons.length > 0

            Repeater {
                model: card.buttons

                Rectangle {
                    id: button
                    required property var modelData
                    width: Math.min(buttonText.implicitWidth + 28, content.width)
                    height: 32
                    radius: Theme.corner(height / 2)
                    color: buttonMouse.containsMouse ? Theme.accent : Theme.surfaceHi

                    Behavior on color {
                        ColorAnimation { duration: Theme.animMed }
                    }

                    Text {
                        id: buttonText
                        anchors {
                            fill: parent
                            leftMargin: 14
                            rightMargin: 14
                        }
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        text: button.modelData.text
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: buttonMouse.containsMouse ? Theme.accentText : Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: buttonMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.run(button.modelData)
                    }
                }
            }
        }
    }
}
