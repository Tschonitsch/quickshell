// lock.qml
// Lock screen. Runs as its own process next to the shell, so the screen stays
// locked when the shell reloads or crashes. Started by hypr/ScreenLock.qml:
//
//   quickshell --no-duplicate --path ~/.config/quickshell/lock.qml
//
// Emergency exit, from a console (Ctrl+Alt+F3):
//
//   quickshell ipc --any-display --path ~/.config/quickshell/lock.qml call lock unlock

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.lock
// ---------- Imports ----------

ShellRoot {
    // ---------- Properties ----------
    id: root

    // Editing the config must not disturb a locked screen.
    settings.watchFiles: false
    // ---------- Properties ----------

    // ---------- Unlock ----------
    // The process has to end as well. The next lock would find it and do nothing.
    function unlock() {
        session.locked = false;
        Qt.quit();
    }

    // The compositor can refuse, for example if something else locked already.
    Timer {
        interval: 5000
        running: true
        onTriggered: {
            if (!session.secure) {
                console.warn("lock: the screen could not be locked");
                Qt.quit();
            }
        }
    }
    // ---------- Unlock ----------

    // ---------- Lock ----------
    WlSessionLock {
        id: session
        locked: true

        WlSessionLockSurface {
            color: "black"

            LockView {
                anchors.fill: parent
                auth: login
                info: details
                leaving: farewell.running
            }
        }
    }
    // ---------- Lock ----------

    // ---------- Login ----------
    LockAuth {
        id: login
        onUnlocked: farewell.start()
    }

    // Time for the closing animation of LockView.qml
    Timer {
        id: farewell
        interval: 400
        onTriggered: root.unlock()
    }

    LockInfo {
        id: details
    }

    IpcHandler {
        target: "lock"

        function unlock(): void {
            root.unlock();
        }
    }
    // ---------- Login ----------
}
