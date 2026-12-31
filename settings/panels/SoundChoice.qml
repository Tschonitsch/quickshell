// SoundChoice.qml
// Picks one of several notification sounds and plays it.

// ---------- Imports ----------
import QtQuick
import qs.config
import qs.notifications
import qs.settings.controls
// ---------- Imports ----------

SettingsChoice {
    // ---------- Properties ----------
    value: Config.notifications.sound
    // ---------- Properties ----------
    // ---------- On Selected ----------
    onSelected: value => {
        Config.notifications.sound = value;
        NotificationService.playSound();
    }
    // ---------- On Selected ----------
}
