// shell.qml
// Entry point of the Quickshell config. Every component lives in its own
// folder; colors and fonts are defined centrally in Theme.qml.

import QtQuick
import Quickshell
import qs.bar
import qs.bar.popouts
import qs.frame
import qs.notifications
import qs.launcher
import qs.settings
import qs.wallpaper
import qs.quick
import qs.hypr

ShellRoot {
    // ---------- Notifications ----------
    Notifications {
        id: notifications
        onPageRequested: page => settingsWindow.open(page)
    }

    // ---------- Quick Menu ----------
    QuickMenu {
        id: quickMenu
        onSettingsRequested: settingsWindow.open()
        onPageRequested: page => settingsWindow.open(page)
        onWallpaperRequested: wallpaperWindow.open()
    }

    // ---------- Screen Frame ----------
    // Its edges open the menus. Those have no window while they are closed.
    ScreenFrame {
        onLauncherRequested: screen => launcher.open(screen.name, true)
        onQuickRequested: screen => quickMenu.open(screen.name, true)
        onNotificationsRequested: screen => notifications.hoverOpen(screen)
    }

    // ---------- Screen Lock ----------
    // Named here, so it watches for missing input from the start.
    readonly property var screenLock: ScreenLock

    // ---------- Screen Time ----------
    // The same, it counts from the start.
    readonly property var screenTime: ScreenTime

    // ---------- Night Light ----------
    // The same, its times count from the start.
    readonly property var nightLight: NightLight

    // ---------- Window Corners ----------
    WindowCorners {}

    // ---------- Status Bar ----------
    Bar {
        // Popups would lie on top of its panels.
        onCoveredScreensChanged: NotificationService.coveredScreens = coveredScreens
        onAudioRequested: settingsWindow.open("Audio")
        onBluetoothRequested: settingsWindow.open("Bluetooth")
        onPageRequested: page => settingsWindow.open(page)
    }

    // ---------- App Launcher ----------
    Launcher {
        id: launcher
        onSettingsRequested: page => settingsWindow.open(page)
        onWallpaperRequested: wallpaperWindow.open()
    }

    // ---------- Settings Window ----------
    SettingsWindow {
        id: settingsWindow
    }

    // ---------- Wallpaper Window ----------
    WallpaperWindow {
        id: wallpaperWindow
    }
}
