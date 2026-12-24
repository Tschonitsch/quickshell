// SettingsPage.qml
// Describes one page of the settings window (see SettingsRegistry.qml).

import QtQuick

QtObject {
    property string title       // name in the sidebar and heading
    property string icon        // Nerd Font glyph
    property string group       // group in the sidebar, empty for none
    property Component content  // content; needs an implicitHeight
    // Parts of the page that can be opened directly by their title
    property list<string> sections
}
