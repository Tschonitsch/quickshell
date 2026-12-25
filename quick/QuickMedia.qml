// QuickMedia.qml
// Current track with cover and playback buttons. A click shows its app.

import QtQuick
import qs
import qs.bar.popouts
import qs.settings.controls

DashboardCard {
    id: card
    required property var player        // MprisPlayer

    height: 64 + 2 * padding

    // ---------- Cover ----------
    Rectangle {
        id: cover
        width: 64
        height: 64
        radius: Theme.corner(14)
        color: Theme.surfaceHi
        clip: true

        SettingsText {
            visible: art.status !== Image.Ready
            anchors.centerIn: parent
            text: "\uf001"
            color: Theme.textMuted
            font.family: Theme.fontIcon
            font.pixelSize: 24
        }

        Image {
            id: art
            anchors.fill: parent
            source: card.player?.trackArtUrl ?? ""
            sourceSize: Qt.size(128, 128)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }

    // ---------- Title ----------
    Column {
        anchors {
            left: cover.right
            leftMargin: 14
            right: buttons.left
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        spacing: 3

        SettingsText {
            width: parent.width
            elide: Text.ElideRight
            text: card.player?.trackTitle || "Unknown title"
            font.weight: Font.Bold
        }

        SettingsText {
            visible: text !== ""
            width: parent.width
            elide: Text.ElideRight
            text: card.player?.trackArtist ?? ""
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
    }

    // ---------- Playback ----------
    Row {
        id: buttons
        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        spacing: 6

        SettingsButton {
            text: "\uf048"
            enabled: card.player?.canGoPrevious ?? false
            onClicked: card.player.previous()
        }

        SettingsButton {
            selected: true
            text: card.player?.isPlaying ? "\uf04c" : "\uf04b"
            enabled: card.player?.canTogglePlaying ?? false
            onClicked: card.player.togglePlaying()
        }

        SettingsButton {
            text: "\uf051"
            enabled: card.player?.canGoNext ?? false
            onClicked: card.player.next()
        }
    }
}
