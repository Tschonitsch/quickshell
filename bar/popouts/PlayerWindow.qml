// PlayerWindow.qml
// Shows the app a media player belongs to, see open-player.py. A singleton, so
// it still works while the dashboard closes.

pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var player: null           // MprisPlayer

    function open(entry) {
        if (!entry || finder.running)
            return;
        player = entry;
        finder.running = true;
    }

    Process {
        id: finder
        command: ["python3", Quickshell.shellPath("bar/popouts/open-player.py"),
            root.player?.dbusName ?? "", root.player?.trackTitle ?? "", root.player?.desktopEntry ?? ""]
        // Without a window the app is asked to show itself.
        onExited: code => {
            if (code !== 0 && root.player?.canRaise)
                root.player.raise();
        }
    }
}
