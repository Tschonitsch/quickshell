// CurrentPlayer.qml
// Media player the user picked, otherwise the one that is playing or was
// playing last.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.bar
// ---------- Imports ----------

Scope {
    // ---------- Properties ----------
    id: root

    // Stopped players still report their last track, and playerctld only
    // repeats another player.
    readonly property var players: Mpris.players.values.filter(entry =>
        entry.playbackState !== MprisPlaybackState.Stopped && !entry.dbusName.endsWith(".playerctld"))
    readonly property var playing: players.find(entry => entry.isPlaying) ?? null
    // When paused, the one that played last stays instead of any other.
    property var lastPlayer: null
    readonly property var remembered: players.find(entry => entry === lastPlayer) ?? null
    // A picked player that was closed does not count.
    readonly property var picked: players.find(entry => entry.dbusName === PlayerChoice.name) ?? null
    readonly property var player: picked ?? (remembered?.isPlaying ? remembered
        : playing ?? remembered ?? players[0] ?? null)
    // ---------- Properties ----------

    // ---------- Remember ----------
    function remember() {
        if (player?.isPlaying)
            lastPlayer = player;
    }
    // ---------- Remember ----------

    // ---------- Handlers ----------
    // Later, because "player" itself depends on the remembered one.
    onPlayerChanged: Qt.callLater(remember)
    onPlayingChanged: Qt.callLater(remember)
    // ---------- Handlers ----------
}
