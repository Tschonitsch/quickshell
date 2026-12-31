// LauncherPanel.qml
// Content of the app launcher: app list on top, search bar and gear below. After
// a "<" the search finds the pages of the settings window and the wallpaper
// switcher instead of apps.
// Knows nothing about its window, so it can be rendered on its own.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.launcher
import qs.settings
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: panel
    // ---------- Properties ----------

    // ---------- Options ----------
    readonly property int padding: 16
    readonly property int rowHeight: 60
    readonly property int visibleRows: 7
    // Prefix for programs with "Terminal=true"
    readonly property var terminalCommand: ["kitty", "-e"]
    // First character that switches from apps to settings
    readonly property string settingsPrefix: "<"
    // ---------- Options ----------

    // ---------- Interface ----------
    property alias query: input.text
    signal closeRequested()
    signal settingsRequested(string page)   // title of a page, empty for the first
    signal wallpaperRequested()

    function reset() {
        input.text = "";
        list.currentIndex = 0;
        list.positionViewAtBeginning();
        input.forceActiveFocus();
        // Also picks up icons of newly installed apps.
        IconIndex.refresh();
    }
    // ---------- Interface ----------

    // ---------- Surface ----------
    implicitWidth: 600
    implicitHeight: rowHeight * visibleRows + searchBar.height + padding * 3
    radius: 32
    color: Theme.bg
    // ---------- Surface ----------

    // ---------- Search ----------
    // An entry is an app, a page from SettingsRegistry or the settings as a whole.
    // Only the last one is also found without the prefix. The wallpaper switcher
    // is listed like a page, although it has its own window.
    SettingsPage {
        id: allSettings
        title: "Settings"
        icon: "\uf013"
        keywords: "einstellungen preferences options configuration konfiguration optionen quickshell"
    }

    SettingsPage {
        id: wallpaperSwitcher
        title: "Wallpaper"
        icon: "\uf03e"
        keywords: "background picture image switcher hintergrund hintergrundbild bild bilder"
    }

    function isPage(entry) {
        return entry instanceof SettingsPage;
    }

    function nameOf(entry) {
        return isPage(entry) ? entry.title : entry.name;
    }

    // Lower is better, -1 means no match.
    function score(entry, needle) {
        const name = nameOf(entry).toLowerCase();
        if (name.startsWith(needle))
            return 0;
        if (name.split(/[\s\-_.]+/).some(word => word.startsWith(needle)))
            return 1;
        if (name.includes(needle))
            return 2;
        // Only the start of a keyword, short ones would match too much otherwise.
        if (isPage(entry))
            return (" " + entry.keywords.toLowerCase()).includes(" " + needle) ? 3 : -1;
        const extra = [entry.genericName, entry.comment, ...(entry.keywords ?? [])]
            .join(" ").toLowerCase();
        return extra.includes(needle) ? 3 : -1;
    }

    readonly property var results: {
        const typed = input.text.trim().toLowerCase();
        const onlyPages = typed.startsWith(settingsPrefix);
        const needle = onlyPages ? typed.slice(settingsPrefix.length).trim() : typed;
        const byName = (a, b) => nameOf(a).localeCompare(nameOf(b));
        const entries = onlyPages ? [...SettingsRegistry.leaves, wallpaperSwitcher]
            : [...DesktopEntries.applications.values];
        if (needle === "")
            return entries.sort(byName);
        return [...entries, allSettings]
            .map(entry => ({ entry: entry, rank: panel.score(entry, needle) }))
            .filter(hit => hit.rank >= 0)
            .sort((a, b) => a.rank - b.rank || byName(a.entry, b.entry))
            .map(hit => hit.entry);
    }
    // ---------- Search ----------

    // ---------- Launch ----------
    function launch(entry) {
        if (!entry)
            return;
        if (entry === wallpaperSwitcher) {
            panel.wallpaperRequested();
            return;
        }
        if (isPage(entry)) {
            panel.settingsRequested(entry === allSettings ? "" : entry.title);
            return;
        }
        // execute() ignores "Terminal=true", so handle it here.
        if (entry.runInTerminal) {
            Quickshell.execDetached({
                command: [...panel.terminalCommand, ...entry.command],
                workingDirectory: entry.workingDirectory
            });
        } else {
            entry.execute();
        }
        panel.closeRequested();
    }
    // ---------- Launch ----------

    // ---------- App List ----------
    ListView {
        // ---------- Properties ----------
        id: list
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: panel.padding
        }
        height: panel.rowHeight * panel.visibleRows
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        // ---------- Properties ----------
        // ---------- Model ----------
        model: ScriptModel {
            values: panel.results
        }
        // ---------- Model ----------

        // ---------- Select First ----------
        function selectFirst() {
            currentIndex = 0;
            positionViewAtBeginning();
        }
        // ---------- Select First ----------

        // ---------- Highlight ----------
        highlightMoveDuration: 140
        highlightMoveVelocity: -1
        highlightResizeDuration: 0
        highlight: Rectangle {
            radius: Theme.corner(height / 2)
            color: Theme.surfaceHi
        }
        // ---------- Highlight ----------

        // ---------- Entry ----------
        delegate: Item {
            // ---------- Properties ----------
            id: row
            required property var modelData
            required property int index
            readonly property bool isPage: panel.isPage(modelData)
            readonly property string name: panel.nameOf(modelData)
            width: list.width
            height: panel.rowHeight
            // ---------- Properties ----------

            // ---------- Icon Box ----------
            Item {
                id: iconBox
                width: 36
                height: 36
                anchors {
                    left: parent.left
                    leftMargin: 18
                    verticalCenter: parent.verticalCenter
                }

                IconImage {
                    id: appIcon
                    anchors.fill: parent
                    source: row.isPage ? "" : IconIndex.source(row.modelData.icon)
                    visible: status === Image.Ready
                }

                // Settings page: its glyph from the sidebar.
                Text {
                    anchors.centerIn: parent
                    visible: row.isPage
                    text: row.isPage ? row.modelData.icon : ""
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 24
                }

                // Fallback without an icon: first letter.
                Rectangle {
                    anchors.fill: parent
                    visible: !row.isPage && !appIcon.visible
                    radius: Theme.corner(width / 2)
                    color: Theme.accent

                    Text {
                        anchors.centerIn: parent
                        text: row.name.charAt(0).toUpperCase()
                        color: Theme.accentText
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXL
                        font.weight: Font.Bold
                    }
                }
            }
            // ---------- Icon Box ----------

            // ---------- Name and Description ----------
            Column {
                anchors {
                    left: iconBox.right
                    leftMargin: 14
                    right: parent.right
                    rightMargin: 22
                    verticalCenter: parent.verticalCenter
                }
                spacing: 2

                Text {
                    width: parent.width
                    text: row.name
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeLarge
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    text: row.modelData === allSettings ? "Open the settings window"
                        : row.modelData === wallpaperSwitcher ? "Open the wallpaper switcher"
                        : row.isPage ? "Settings"
                        : row.modelData.comment || row.modelData.genericName
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
            // ---------- Name and Description ----------

            // ---------- Row Mouse ----------
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                // Only real mouse movement selects, not just opening.
                onPositionChanged: list.currentIndex = row.index
                onClicked: panel.launch(row.modelData)
            }
            // ---------- Row Mouse ----------
        }
        // ---------- Entry ----------
    }
    // ---------- App List ----------

    // ---------- Empty Result ----------
    Text {
        anchors.centerIn: list
        visible: list.count === 0
        text: "Nothing found"
        color: Theme.textMuted
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeLarge
    }
    // ---------- Empty Result ----------

    // ---------- Search Bar ----------
    Rectangle {
        id: searchBar
        anchors {
            left: parent.left
            right: settingsButton.left
            rightMargin: 10
            bottom: parent.bottom
            leftMargin: panel.padding
            bottomMargin: panel.padding
        }
        height: 52
        radius: Theme.corner(height / 2)
        color: Theme.surfaceHi

        Text {
            anchors.fill: input
            visible: input.text === ""
            verticalAlignment: Text.AlignVCenter
            text: "Search apps, " + panel.settingsPrefix + " for settings …"
            color: Theme.textMuted
            font: input.font
        }

        TextInput {
            id: input
            anchors {
                fill: parent
                leftMargin: 24
                rightMargin: 24
            }
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            focus: true
            color: Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.accentText
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeLarge

            // Again after the list has changed: a better match that is inserted
            // above the selected one would move the selection down.
            onTextChanged: {
                list.selectFirst();
                Qt.callLater(list.selectFirst);
            }

            // ---------- Keyboard ----------
            Keys.onEscapePressed: panel.closeRequested()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onTabPressed: list.incrementCurrentIndex()
            Keys.onBacktabPressed: list.decrementCurrentIndex()
            onAccepted: panel.launch(panel.results[list.currentIndex])
            // ---------- Keyboard ----------
        }
    }
    // ---------- Search Bar ----------

    // ---------- Settings Button ----------
    // Launcher.qml forwards the signal, shell.qml opens the window.
    Rectangle {
        // ---------- Properties ----------
        id: settingsButton
        anchors {
            right: parent.right
            bottom: parent.bottom
            margins: panel.padding
        }
        width: 52
        height: 52
        radius: Theme.corner(width / 2)
        color: settingsMouse.containsMouse ? Theme.accent : Theme.surfaceHi
        // ---------- Properties ----------

        // ---------- Color Fade ----------
        Behavior on color {
            ColorAnimation { duration: Theme.animMed }
        }
        // ---------- Color Fade ----------

        // ---------- Gear (drawn, no icon font needed) ----------
        Item {
            id: gear
            anchors.centerIn: parent
            width: 22
            height: 22
            readonly property color ink: settingsMouse.containsMouse
                ? Theme.accentText : Theme.textDim

            Repeater {
                model: 4

                Rectangle {
                    required property int index
                    anchors.centerIn: parent
                    width: 5
                    height: gear.height
                    radius: 1.5
                    rotation: index * 45
                    color: gear.ink
                    antialiasing: true
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: 16
                height: 16
                radius: Theme.corner(8)
                color: gear.ink
            }

            Rectangle {
                anchors.centerIn: parent
                width: 7
                height: 7
                radius: 3.5
                color: settingsButton.color
            }
        }

        MouseArea {
            id: settingsMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: panel.settingsRequested("")
        }
        // ---------- Gear (drawn, no icon font needed) ----------
    }
    // ---------- Settings Button ----------
}
