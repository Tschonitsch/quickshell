// Colors.qml
// Color scheme from colors.json, which Matugen rewrites for every wallpaper
// (template: ~/.config/matugen/templates/quickshell.json). The colors are data
// instead of code, so they change live, without reloading Quickshell.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    readonly property color background: scheme.background
    readonly property color surface: scheme.surface
    readonly property color surfaceHi: scheme.surfaceHi
    readonly property color text: scheme.text
    readonly property color subtext: scheme.subtext
    readonly property color textMuted: scheme.textMuted
    readonly property color accent: scheme.accent
    readonly property color accentText: scheme.accentText
    readonly property color border: scheme.border
    readonly property color borderSubtle: scheme.borderSubtle
    readonly property color error: scheme.error
    readonly property color errorBright: scheme.errorBright
    // ---------- Properties ----------

    // ---------- Color File ----------
    FileView {
        path: Quickshell.shellPath("colors.json")
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onLoadFailed: error =>
            console.warn("Colors: cannot read colors.json: " + FileViewError.toString(error))

        JsonAdapter {
            id: scheme
            // Used until Matugen has written the file
            property string background: "#131315"
            property string surface: "#201f21"
            property string surfaceHi: "#2a2a2b"
            property string text: "#e5e1e3"
            property string subtext: "#c9c6c7"
            property string textMuted: "#929092"
            property string accent: "#c5c5d6"
            property string accentText: "#2e303d"
            property string border: "#929092"
            property string borderSubtle: "#474648"
            property string error: "#ffb4ab"
            property string errorBright: "#ffdad6"
        }
    }
    // ---------- Color File ----------
}
