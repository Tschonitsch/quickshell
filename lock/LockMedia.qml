// LockMedia.qml
// Current track with a large cover and playback buttons.

// ---------- Imports ----------
import QtQuick
import Quickshell.Widgets
import qs
import qs.lock
import qs.settings.controls
// ---------- Imports ----------

LockTile {
    // ---------- Properties ----------
    id: tile
    required property var player        // MprisPlayer or null
    // ---------- Properties ----------

    // ---------- Nothing Playing ----------
    Column {
        visible: tile.player === null
        anchors.centerIn: parent
        spacing: 12

        SettingsText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "\uf001"
            color: Theme.textMuted
            font.family: Theme.fontIcon
            font.pixelSize: 40
        }

        SettingsText {
            text: "Nothing playing"
            color: Theme.textMuted
        }
    }
    // ---------- Nothing Playing ----------

    // ---------- Cover ----------
    ClippingRectangle {
        id: cover
        visible: tile.player !== null
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(parent.width, parent.height - texts.height - buttons.height - 28)
        height: width
        radius: Theme.corner(24)
        color: Theme.surfaceHi

        SettingsText {
            visible: art.status !== Image.Ready
            anchors.centerIn: parent
            text: "\uf001"
            color: Theme.textMuted
            font.family: Theme.fontIcon
            font.pixelSize: 40
        }

        Image {
            id: art
            anchors.fill: parent
            source: tile.player?.trackArtUrl ?? ""
            sourceSize: Qt.size(512, 512)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }
    // ---------- Cover ----------

    // ---------- Title ----------
    Column {
        id: texts
        visible: tile.player !== null
        anchors {
            left: parent.left
            right: parent.right
            bottom: buttons.top
            bottomMargin: 14
        }
        spacing: 3

        SettingsText {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: tile.player?.trackTitle || "Unknown title"
            font.weight: Font.Bold
        }

        SettingsText {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: tile.player?.trackArtist ?? ""
            color: Theme.textMuted
            font.pixelSize: Theme.fontSizeSmall
        }
    }
    // ---------- Title ----------

    // ---------- Playback ----------
    Row {
        id: buttons
        visible: tile.player !== null
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
        }
        spacing: 8

        SettingsButton {
            text: "\uf048"
            enabled: tile.player?.canGoPrevious ?? false
            onClicked: tile.player.previous()
        }

        SettingsButton {
            selected: true
            text: tile.player?.isPlaying ? "\uf04c" : "\uf04b"
            enabled: tile.player?.canTogglePlaying ?? false
            onClicked: tile.player.togglePlaying()
        }

        SettingsButton {
            text: "\uf051"
            enabled: tile.player?.canGoNext ?? false
            onClicked: tile.player.next()
        }
    }
    // ---------- Playback ----------
}
