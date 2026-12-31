// ScreenLock.qml
// Locks the screen, on request or after a while without input. The lock screen
// itself is lock.qml.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.hypr
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: root
    // ---------- Properties ----------

    // ---------- Lock ----------
    // Does nothing if the screen is already locked. A process of its own, so the
    // screen stays locked when the shell reloads or ends.
    function lock() {
        Quickshell.execDetached(["quickshell", "--no-duplicate", "--path", Quickshell.shellPath("lock.qml")]);
    }
    // ---------- Lock ----------

    // ---------- Automatic ----------
    // A controller does not count as input, so never while game mode is on.
    IdleMonitor {
        enabled: Config.lock.minutes > 0 && !GameMode.active
        timeout: Math.max(1, Config.lock.minutes) * 60
        respectInhibitors: Config.lock.waitForVideos
        onIsIdleChanged: {
            if (isIdle)
                root.lock();
        }
    }
    // ---------- Automatic ----------
}
