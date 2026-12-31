// SettingsPage.qml
// Describes one page of the settings window (see SettingsRegistry.qml).

// ---------- Imports ----------
import QtQuick
// ---------- Imports ----------

QtObject {
    // ---------- Properties ----------
    property string title       // name in the sidebar and heading
    property string icon        // Nerd Font glyph
    property string group       // group in the sidebar, empty for none
    property string subtitle    // few words below the name in the sidebar
    property string keywords    // other words the search finds the page with
    property Component content  // content; needs an implicitHeight
    // Parts of the page that can be opened directly by their title
    property list<string> sections
    // Buttons for the parts of the page even when all of it is visible
    property bool keepTabs: false
    // Pages shown as tabs of this one, instead of its own content
    property list<QtObject> parts
    // ---------- Properties ----------
}
