// TextShadow.qml
// Soft shadow that keeps text readable on any background. Used as layer.effect.

import QtQuick.Effects
import qs

MultiEffect {
    shadowEnabled: true
    shadowColor: Theme.bg
    shadowBlur: 0.4
    shadowScale: 1.02
}
