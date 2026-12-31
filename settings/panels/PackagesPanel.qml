// PackagesPanel.qml
// Search packages, mark several of them and install or remove them. A click on a
// name shows its details. Installing is confirmed by a second click, removing by
// a third one.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.settings
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: panel
    spacing: 12

    property string mode: "repo"        // "repo", "aur" or "remove"
    property string current             // package whose details are shown
    readonly property bool removing: mode === "remove"
    readonly property var marked: PackageStore.marked[mode]
    readonly property var markedSet: new Set(marked)
    readonly property int maximum: 200  // names in the list at once
    // ---------- Properties ----------

    // ---------- On Completed ----------
    Component.onCompleted: {
        PackageStore.load(mode);
        field.focusInput();
    }
    // ---------- On Completed ----------

    // ---------- Refresh Timer ----------
    // Sees what the terminal has done.
    Timer {
        interval: 3000
        running: panel.visible
        repeat: true
        onTriggered: PackageStore.refreshInstalled()
    }
    // ---------- Refresh Timer ----------

    // ---------- Search ----------
    // Every word has to occur. The exact name comes first, then names that
    // start with the first word.
    readonly property var matches: {
        const names = PackageStore.list(mode);
        const words = field.text.toLowerCase().split(/\s+/).filter(word => word !== "");
        if (words.length === 0) {
            const first = marked.slice().sort();
            const chosen = new Set(first);
            return { total: names.length, shown: [...first,
                ...names.slice(0, maximum + first.length).filter(name => !chosen.has(name))].slice(0, maximum) };
        }
        const exact = [], start = [], rest = [];
        for (const name of names) {
            if (!words.every(word => name.includes(word)))
                continue;
            (name === words[0] ? exact : name.startsWith(words[0]) ? start : rest).push(name);
        }
        return { total: exact.length + start.length + rest.length,
                 shown: exact.concat(start, rest).slice(0, maximum) };
    }

    function select(name) {
        current = name;
        PackageStore.show(mode, name);
    }

    function canMark(name) {
        return removing || !PackageStore.installedSet.has(name);
    }

    function toggle(name) {
        if (canMark(name))
            PackageStore.toggle(mode, name);
    }

    // Moves the selection, for the arrow keys.
    function move(step) {
        const names = matches.shown;
        if (names.length === 0)
            return;
        const index = names.indexOf(current);
        const next = index < 0 ? 0 : Math.max(0, Math.min(names.length - 1, index + step));
        select(names[next]);
        list.positionViewAtIndex(next, ListView.Contain);
    }
    // ---------- Search ----------

    // ---------- Confirmation ----------
    readonly property int clicksNeeded: removing ? 3 : 2
    property int clicks: 0
    property double lastClick: 0

    onMarkedChanged: clicks = 0

    Timer {
        id: forget
        interval: 10000
        onTriggered: panel.clicks = 0
    }

    function confirm() {
        // A double click counts once.
        const now = Date.now();
        if (now - lastClick < 400)
            return;
        lastClick = now;
        if (clicks + 1 < clicksNeeded) {
            clicks++;
            if (removing && clicks === 1)
                PackageStore.preview();
            forget.restart();
            return;
        }
        forget.stop();
        clicks = 0;
        PackageStore.run(mode);
    }

    // What the next click leads to
    readonly property string warning: {
        if (clicks === 0)
            return "";
        if (!removing)
            return "Install " + marked.join(", ") + "?";
        if (PackageStore.removalError !== "")
            return PackageStore.removalError;
        if (PackageStore.previewing)
            return "Checking …";
        return "This removes " + PackageStore.removal.length + " packages: " + PackageStore.removal.join(", ");
    }

    Rectangle {
        // ---------- Properties ----------
        width: parent.width
        height: content.height + 32
        radius: Theme.corner(24)
        color: Theme.surface
        // ---------- Properties ----------

        // ---------- Content ----------
        Column {
            // ---------- Properties ----------
            id: content
            x: 16
            y: 16
            width: parent.width - 32
            spacing: 10
            // ---------- Properties ----------

            // ---------- Field ----------
            SearchField {
                id: field
                width: parent.width
                placeholder: panel.removing ? "Search installed packages" : "Search packages"
                onMoved: step => panel.move(step)
                onAccepted: panel.toggle(panel.current)
                onTextChanged: list.positionViewAtBeginning()
            }
            // ---------- Field ----------

            // ---------- Body ----------
            Row {
                // ---------- Properties ----------
                id: body
                width: parent.width
                // Fills the window, so the page itself does not have to scroll.
                height: Math.max(260, Window.height - 92 - field.height - footer.height - 110)
                spacing: 10
                // ---------- Properties ----------

                // ---------- List ----------
                Item {
                    // ---------- Properties ----------
                    width: Math.round(parent.width * 0.4)
                    height: parent.height
                    // ---------- Properties ----------

                    // ---------- List ----------
                    ListView {
                        // ---------- Properties ----------
                        id: list
                        anchors.fill: parent
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        // ---------- Properties ----------
                        // ---------- Line ----------
                        model: ScriptModel {
                            values: panel.matches.shown
                        }
                        // ---------- Line ----------

                        // ---------- Line ----------
                        delegate: Rectangle {
                            // ---------- Properties ----------
                            id: line
                            required property string modelData
                            readonly property bool selected: modelData === panel.current
                            readonly property bool ticked: panel.markedSet.has(modelData)
                            readonly property bool present: !panel.removing
                                && PackageStore.installedSet.has(modelData)
                            width: list.width
                            height: 32
                            radius: Theme.corner(height / 2)
                            color: selected ? Theme.surfaceHi
                                : mouse.containsMouse ? Theme.hovered(Theme.surface) : "transparent"
                            border.width: selected ? 1 : 0
                            border.color: Theme.accent
                            // ---------- Properties ----------

                            // ---------- Mouse ----------
                            MouseArea {
                                id: mouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: panel.select(line.modelData)
                            }
                            // ---------- Mouse ----------

                            // ---------- Mark ----------
                            Rectangle {
                                id: box
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                width: 18
                                height: 18
                                radius: Theme.corner(6)
                                visible: !line.present
                                color: line.ticked ? Theme.accent : "transparent"
                                border.width: line.ticked ? 0 : 2
                                border.color: Theme.textMuted

                                Text {
                                    anchors.centerIn: parent
                                    visible: line.ticked
                                    text: "\uf00c"
                                    color: Theme.accentText
                                    font.family: Theme.fontIcon
                                    font.pixelSize: 11
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -7
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        panel.toggle(line.modelData);
                                        panel.select(line.modelData);
                                    }
                                }
                            }

                            SettingsText {
                                anchors {
                                    left: parent.left
                                    leftMargin: 38
                                    right: tag.left
                                    rightMargin: 8
                                    verticalCenter: parent.verticalCenter
                                }
                                elide: Text.ElideRight
                                text: line.modelData
                                color: line.present ? Theme.textMuted : Theme.text
                                font.pixelSize: Theme.fontSizeSmall
                            }

                            SettingsText {
                                id: tag
                                anchors {
                                    right: parent.right
                                    rightMargin: 12
                                    verticalCenter: parent.verticalCenter
                                }
                                text: line.present ? "installed" : ""
                                color: Theme.textMuted
                                font.pixelSize: Theme.fontSizeSmall
                            }
                            // ---------- Mark ----------
                        }
                        // ---------- Line ----------
                    }
                    // ---------- List ----------

                    // ---------- Empty List Text ----------
                    SettingsText {
                        anchors.centerIn: parent
                        width: parent.width - 20
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        visible: list.count === 0
                        text: PackageStore.errors[panel.mode]
                            || (PackageStore.list(panel.mode).length === 0 ? "Loading …" : "Nothing found")
                        color: Theme.textMuted
                    }
                    // ---------- Empty List Text ----------
                }
                // ---------- List ----------

                // ---------- Details ----------
                Rectangle {
                    width: parent.width - Math.round(parent.width * 0.4) - parent.spacing
                    height: parent.height
                    radius: Theme.corner(16)
                    color: Theme.bg

                    Flickable {
                        id: info
                        anchors {
                            fill: parent
                            margins: 12
                        }
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        contentWidth: width
                        contentHeight: details.height

                        SettingsText {
                            id: details
                            width: parent.width
                            text: panel.current === "" ? "Click a package to see its details"
                                : PackageStore.details
                            onTextChanged: info.contentY = 0
                            wrapMode: Text.Wrap
                            color: panel.current === "" ? Theme.textMuted : Theme.text
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }
                }
                // ---------- Details ----------
            }
            // ---------- Body ----------

            // ---------- Actions ----------
            Column {
                id: footer
                width: parent.width
                spacing: 6

                SettingsText {
                    width: parent.width
                    leftPadding: 12
                    visible: text !== ""
                    text: panel.warning
                    color: Theme.error
                    wrapMode: Text.Wrap
                    maximumLineCount: 4
                    elide: Text.ElideRight
                    font.pixelSize: Theme.fontSizeSmall
                }

                SettingsActionBar {
                    text: panel.marked.length > 0 ? panel.marked.length + " marked: " + panel.marked.join(", ")
                        : panel.matches.total > panel.matches.shown.length
                        ? panel.matches.shown.length + " of " + panel.matches.total + " shown, type to search"
                        : panel.matches.total + " packages, tick the ones to " + (panel.removing ? "remove" : "install")

                    SettingsButton {
                        visible: panel.marked.length > 0
                        text: panel.clicks > 0 ? "Cancel" : "Clear"
                        onClicked: {
                            if (panel.clicks > 0)
                                panel.clicks = 0;
                            else
                                PackageStore.setMarked(panel.mode, []);
                        }
                    }

                    SettingsButton {
                        readonly property string verb: panel.removing ? "Remove" : "Install"
                        // Not before it is known what gets removed.
                        enabled: panel.marked.length > 0 && !(panel.removing && panel.clicks > 0
                            && (PackageStore.previewing || PackageStore.removalError !== ""))
                        selected: panel.clicks > 0
                        text: panel.clicks === 0 ? verb
                            : panel.clicks === panel.clicksNeeded - 1 ? "Click again to " + verb.toLowerCase()
                            : "Really remove?"
                        onClicked: panel.confirm()
                    }
                }
            }
            // ---------- Actions ----------
        }
        // ---------- Content ----------
    }
    // ---------- Confirmation ----------
}
