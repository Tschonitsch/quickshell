// SoundChoice.qml
// Picks one of several notification sounds and plays it.

import QtQuick
import qs.config
import qs.notifications
import qs.settings.controls

SettingsChoice {
    value: Config.notifications.sound
    onSelected: value => {
        Config.notifications.sound = value;
        NotificationService.playSound();
    }
}
