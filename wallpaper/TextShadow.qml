// TextShadow.qml
// Soft shadow that keeps text readable on any background. Used as layer.effect.

// ---------- Imports ----------
import QtQuick.Effects
import qs
// ---------- Imports ----------

MultiEffect {
    // ---------- Properties ----------
    shadowEnabled: true
    shadowColor: Theme.bg
    shadowBlur: 0.4
    shadowScale: 1.02
    // ---------- Properties ----------
}
