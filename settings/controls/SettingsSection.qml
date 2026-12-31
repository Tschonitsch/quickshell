// SettingsSection.qml
// Titled part of a page that holds several cards. Like a SettingsCard, it gets
// its own tab at the top of the page.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: section
    property string title
    property string icon                 // optional, before the title
    width: parent ? parent.width : implicitWidth
    spacing: 12
    // ---------- Properties ----------

    // ---------- Flash ----------
    // Briefly highlights the title, used when jumping to it from a tab.
    function flash() {
        fade.restart();
    }
    // ---------- Flash ----------

    // ---------- Heading ----------
    Text {
        id: heading
        leftPadding: 8
        text: section.icon ? section.icon + "  " + section.title : section.title
        color: Theme.text
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeXL
        font.weight: Font.Bold

        ColorAnimation {
            id: fade
            target: heading
            property: "color"
            from: Theme.accent
            to: Theme.text
            duration: 1200
            easing.type: Easing.InCubic
        }
    }
    // ---------- Heading ----------
}
