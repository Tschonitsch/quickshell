// PlayerPosition.qml
// Where a media player is in its track. Players do not report their position by
// themselves, so it is asked for regularly while this exists.

import QtQuick
import Quickshell

Scope {
    id: root
    property var player: null           // MprisPlayer
    property real position: 0           // seconds
    readonly property real length: player?.lengthSupported ? player.length : 0
    readonly property real level: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0

    function update() {
        position = player?.position ?? 0;
    }

    function seek(seconds) {
        if (!player?.canSeek)
            return;
        player.position = seconds;
        position = seconds;
    }

    // 84 -> "1:24"
    function clock(seconds) {
        const whole = Math.max(0, Math.floor(seconds));
        return Math.floor(whole / 60) + ":" + String(whole % 60).padStart(2, "0");
    }

    // Later, because this also happens while the texts are being built.
    onPlayerChanged: Qt.callLater(update)

    Timer {
        interval: 200
        running: root.player !== null
        repeat: true
        triggeredOnStart: true
        onTriggered: root.update()
    }
}
