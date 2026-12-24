// LauncherPanel.qml
// Content of the app launcher: app list on top, search bar and gear below.
// Knows nothing about its window, so it can be rendered on its own.

import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.launcher

Rectangle {
    id: panel

    // ---------- Options ----------
    readonly property int padding: 16
    readonly property int rowHeight: 60
    readonly property int visibleRows: 7
    // Prefix for programs with "Terminal=true"
    readonly property var terminalCommand: ["kitty", "-e"]

    // ---------- Interface ----------
    property alias query: input.text
    signal closeRequested()
    signal settingsRequested()

    function reset() {
        input.text = "";
        list.currentIndex = 0;
        list.positionViewAtBeginning();
        input.forceActiveFocus();
        // Also picks up icons of newly installed apps.
        IconIndex.refresh();
    }

    // ---------- Surface ----------
    implicitWidth: 600
    implicitHeight: rowHeight * visibleRows + searchBar.height + padding * 3
    radius: 32
    color: Theme.bg

    // ---------- Search ----------
    // Lower is better, -1 means no match.
    function score(entry, needle) {
        const name = entry.name.toLowerCase();
        if (name.startsWith(needle))
            return 0;
        if (name.split(/[\s\-_.]+/).some(word => word.startsWith(needle)))
            return 1;
        if (name.includes(needle))
            return 2;
        const extra = [entry.genericName, entry.comment, ...(entry.keywords ?? [])]
            .join(" ").toLowerCase();
        return extra.includes(needle) ? 3 : -1;
    }

    readonly property var results: {
        const needle = input.text.trim().toLowerCase();
        const byName = (a, b) => a.name.localeCompare(b.name);
        const apps = [...DesktopEntries.applications.values];
        if (needle === "")
            return apps.sort(byName);
        return apps
            .map(entry => ({ entry: entry, rank: panel.score(entry, needle) }))
            .filter(hit => hit.rank >= 0)
            .sort((a, b) => a.rank - b.rank || byName(a.entry, b.entry))
            .map(hit => hit.entry);
    }

    // ---------- Launch ----------
    function launch(entry) {
        if (!entry)
            return;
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

    // ---------- App List ----------
    ListView {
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
        model: ScriptModel {
            values: panel.results
        }

        // ---------- Highlight ----------
        highlightMoveDuration: 140
        highlightMoveVelocity: -1
        highlightResizeDuration: 0
        highlight: Rectangle {
            radius: Theme.corner(height / 2)
            color: Theme.surfaceHi
        }

        // ---------- Entry ----------
        delegate: Item {
            id: row
            required property var modelData
            required property int index
            width: list.width
            height: panel.rowHeight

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
                    source: IconIndex.source(row.modelData.icon)
                    visible: status === Image.Ready
                }

                // Fallback without an icon: first letter.
                Rectangle {
                    anchors.fill: parent
                    visible: !appIcon.visible
                    radius: width / 2
                    color: Theme.accent

                    Text {
                        anchors.centerIn: parent
                        text: row.modelData.name.charAt(0).toUpperCase()
                        color: Theme.accentText
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXL
                        font.weight: Font.Bold
                    }
                }
            }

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
                    text: row.modelData.name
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
                    text: row.modelData.comment || row.modelData.genericName
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                // Only real mouse movement selects, not just opening.
                onPositionChanged: list.currentIndex = row.index
                onClicked: panel.launch(row.modelData)
            }
        }
    }

    // ---------- Empty Result ----------
    Text {
        anchors.centerIn: list
        visible: list.count === 0
        text: "No apps found"
        color: Theme.textMuted
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeLarge
    }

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
            text: "Search apps …"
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

            onTextChanged: {
                list.currentIndex = 0;
                list.positionViewAtBeginning();
            }

            // ---------- Keyboard ----------
            Keys.onEscapePressed: panel.closeRequested()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onTabPressed: list.incrementCurrentIndex()
            Keys.onBacktabPressed: list.decrementCurrentIndex()
            onAccepted: panel.launch(panel.results[list.currentIndex])
        }
    }

    // ---------- Settings Button ----------
    // Launcher.qml forwards the signal, shell.qml opens the window.
    Rectangle {
        id: settingsButton
        anchors {
            right: parent.right
            bottom: parent.bottom
            margins: panel.padding
        }
        width: 52
        height: 52
        radius: width / 2
        color: settingsMouse.containsMouse ? Theme.accent : Theme.surfaceHi

        Behavior on color {
            ColorAnimation { duration: Theme.animMed }
        }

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
            onClicked: panel.settingsRequested()
        }
    }
}
