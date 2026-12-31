//  _____  _   _  ___  __  __  ___
// |_   _|| |_| || __||  \/  || __|
//   | |  |  _  || _| | |\/| || _|
//   |_|  |_| |_||___||_|  |_||___|
//
// Theme.qml
// Minimal standalone theme for the notification-only config.
//
// All colors come from Colors.qml, which updates live when Matugen
// generates a new color scheme for a wallpaper (see ~/.config/matugen/templates/quickshell.json
// and ~/.config/quickshell/wallpaper/apply.sh). Font, text size and corners
// come from the settings (Appearance page), the rest is fixed here.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import qs
import qs.config
// ---------- Imports ----------

Singleton {
    // ---------- Colors (Matugen) ----------
    readonly property color bg:           Colors.background
    readonly property color surface:      Colors.surface
    readonly property color surfaceHi:    Colors.surfaceHi

    // Thin line around the frame, the bar and everything that opens from them
    readonly property color border:       Colors.borderSubtle

    readonly property color text:         Colors.text
    readonly property color textDim:      Colors.subtext
    readonly property color textMuted:    Colors.textMuted

    readonly property color accent:       Colors.accent
    readonly property color accentText:   Colors.accentText

    readonly property color error:        Colors.error
    readonly property color errorBright:  Colors.errorBright

    // Under the mouse every button gets a little lighter (darker on light themes).
    function hovered(color) {
        return Qt.tint(color, Qt.alpha(text, 0.26));
    }
    // ---------- Colors (Matugen) ----------

    // ---------- Geometry ----------
    readonly property int barHeight:  32
    readonly property int radius:     6
    // The panels of the workspaces and the tools, so moving from one to the
    // other does not change the width.
    readonly property int leftPanelWidth: 420
    readonly property int frameWidth: 10     // frame around the screen
    readonly property int frameRadius: Math.round(corner(20)) // its inner corners
    readonly property int borderWidth: 1     // line around it, 0 for none
    // ---------- Geometry ----------

    // ---------- Corners ----------
    // 1 is fully round, 0 has square corners.
    readonly property real roundness:
        ({ square: 0, small: 0.3, medium: 0.6 })[Config.appearance.corners] ?? 1

    // Radius scaled by the setting. The windows of Hyprland follow frameRadius,
    // see hypr/WindowCorners.qml.
    function corner(radius) {
        return radius * roundness;
    }
    // ---------- Corners ----------

    // ---------- Animations ----------
    readonly property int animMed:  140
    // ---------- Animations ----------

    // ---------- Fonts ----------
    readonly property string fontMono:  Config.appearance.font
    readonly property string fontIcon:  "JetBrainsMono Nerd Font"
    // Nerd Fonts have a variant with icons in their natural width.
    readonly property string fontBar:   fontMono.replace(/ Nerd Font$/, " Nerd Font Propo")

    // Limited, a wrong value in config.json must not make the shell unusable.
    readonly property int fontSizeNormal: Math.max(11, Math.min(17, Config.appearance.fontSize))
    readonly property int fontSizeBadge:  fontSizeNormal - 4
    readonly property int fontSizeSmall:  fontSizeNormal - 2
    readonly property int fontSizeBar:    fontSizeNormal - 1
    readonly property int fontSizeLarge:  fontSizeNormal + 2
    readonly property int fontSizeXL:     fontSizeNormal + 4

    readonly property int iconSize: fontSizeNormal
    // ---------- Fonts ----------
}
