// MediaPopout.qml
// Full title and artist of the current track, with playback buttons.

import QtQuick
import qs
import qs.bar
import qs.bar.popouts
import qs.settings.controls

PopoutPage {
    id: page
    property var player: null

    title: player?.identity ?? "Media"
    icon: "\uf001"

    BarText {
        width: parent.width
        wrapMode: Text.Wrap
        maximumLineCount: 3
        elide: Text.ElideRight
        text: page.player?.trackTitle || "Unknown title"
        color: Theme.text
        font.pixelSize: Theme.fontSizeNormal
    }

    PopoutRow {
        label: "Artist"
        value: page.player?.trackArtist ?? ""
    }

    PopoutRow {
        label: "Album"
        value: page.player?.trackAlbum ?? ""
    }

    Row {
        spacing: 6

        SettingsButton {
            text: "\uf048"
            enabled: page.player?.canGoPrevious ?? false
            onClicked: page.player.previous()
        }

        SettingsButton {
            text: page.player?.isPlaying ? "\uf04c" : "\uf04b"
            enabled: page.player?.canTogglePlaying ?? false
            onClicked: page.player.togglePlaying()
        }

        SettingsButton {
            text: "\uf051"
            enabled: page.player?.canGoNext ?? false
            onClicked: page.player.next()
        }
    }
}
