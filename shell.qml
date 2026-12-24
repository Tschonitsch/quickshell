// shell.qml
// Entry point of the Quickshell config. Every component lives in its own
// folder; colors and fonts are defined centrally in Theme.qml.

import QtQuick
import Quickshell
import qs.bar
import qs.frame
import qs.notifications
import qs.brightness
import qs.launcher
import qs.settings
import qs.wallpaper
import qs.ai

ShellRoot {
    // ---------- Notifications ----------
    Notifications {}

    // ---------- Brightness Slider ----------
    Variants {
        model: Quickshell.screens
        BrightnessPopup {}
    }

    // ---------- AI Chat ----------
    ChatWindow {}

    // ---------- Screen Frame ----------
    ScreenFrame {}

    // ---------- Status Bar ----------
    Bar {
        onLauncherRequested: launcher.open()
        onAudioRequested: settingsWindow.open("Audio")
        onBluetoothRequested: settingsWindow.open("Bluetooth")
        onPageRequested: page => settingsWindow.open(page)
    }

    // ---------- App Launcher ----------
    Launcher {
        id: launcher
        onSettingsRequested: settingsWindow.open()
    }

    // ---------- Settings Window ----------
    SettingsWindow {
        id: settingsWindow
    }

    // ---------- Wallpaper Window ----------
    WallpaperWindow {}
}
