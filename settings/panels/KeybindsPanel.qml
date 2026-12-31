// KeybindsPanel.qml
// All shortcuts in two tabs: those of Hyprland and those of Quickshell. The
// search looks through both of them.

// ---------- Imports ----------
import QtQuick
import qs
import qs.settings
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 14
    property int tab: 0
    readonly property bool searching: field.text.trim() !== ""
    readonly property bool nothingFound: searching && store.error === ""
        && !store.binds.some(bind => store.matches(bind, bind.group, field.text))
        && !store.windowKeys.some(group => found(group.binds, group.title).length > 0)
    // ---------- Properties ----------

    // ---------- Found ----------
    function found(binds, title) {
        return searching ? binds.filter(bind => store.matches(bind, title, field.text)) : binds;
    }
    // ---------- Found ----------

    // ---------- Store ----------
    KeybindStore {
        id: store
    }
    // ---------- Store ----------

    // ---------- Search ----------
    SearchField {
        id: field
        width: parent.width
        placeholder: "Search keybinds, e.g. volume or super shift"
    }
    // ---------- Search ----------

    // ---------- Tabs ----------
    Row {
        visible: !panel.searching
        spacing: 6

        Repeater {
            model: ["Hyprland", "Quickshell"]

            SettingsButton {
                required property string modelData
                required property int index
                text: modelData
                selected: panel.tab === index
                onClicked: panel.tab = index
            }
        }
    }

    SettingsText {
        visible: store.error !== ""
        text: store.error
        color: Theme.textMuted
    }

    SettingsText {
        visible: panel.nothingFound
        text: "Nothing found"
        color: Theme.textMuted
    }
    // ---------- Tabs ----------

    // ---------- Hyprland ----------
    Column {
        visible: panel.searching || panel.tab === 0
        width: parent.width
        spacing: 12

        Repeater {
            model: store.groups

            KeybindCard {
                required property string modelData
                title: modelData
                binds: panel.found(store.binds.filter(bind => bind.group === modelData), modelData)
                visible: binds.length > 0
            }
        }
    }
    // ---------- Hyprland ----------

    // ---------- Quickshell ----------
    Column {
        visible: panel.searching || panel.tab === 1
        width: parent.width
        spacing: 12

        // Those of Hyprland again, so not in the results of a search
        KeybindCard {
            title: "Everywhere"
            binds: store.binds.filter(bind => bind.quickshell)
            visible: !panel.searching && binds.length > 0
        }

        Repeater {
            model: store.windowKeys

            KeybindCard {
                required property var modelData
                title: modelData.title
                binds: panel.found(modelData.binds, modelData.title)
                visible: binds.length > 0
            }
        }
    }
    // ---------- Quickshell ----------
}
