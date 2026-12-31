// NotificationCenterView.qml
// Content of the notification center, built like the quick menu on the other
// side: tabs, how many notifications there are, tiles, and below them the
// notifications in groups per app, the newest group first, and at the bottom the
// statistics of today. The second tab has the screen time of today, the third
// one the clipboard.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.bar.popouts
import qs.config
import qs.notifications
import qs.quick
import qs.settings.controls
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: view
    // ---------- Properties ----------

    // ---------- Interface ----------
    property var notifs: []             // newest first
    property var timeTextFor: id => ""
    signal settingsRequested()
    signal statsRequested()             // the page with the last seven days
    signal screenTimeRequested()        // the settings page of the screen time
    signal windowShown()                // from the screen time
    signal typingStarted()              // a reply needs the keyboard

    readonly property int padding: 16
    readonly property int gap: 10
    implicitWidth: 480
    // ---------- Interface ----------

    // ---------- Tabs ----------
    property int tab: 0
    property bool animated: false       // not while it is being built
    property int direction: 1           // 1: to a tab further right

    readonly property var groups: {
        const found = new Map();
        for (const notif of notifs) {
            const name = NotificationInfo.appName(notif);
            found.set(name, [...(found.get(name) ?? []), notif]);
        }
        return found;
    }

    TabBar {
        id: tabBar
        x: view.padding
        y: view.padding
        width: parent.width - 2 * view.padding
        tabs: ["Inbox", "Screen time", "Clipboard"]
        icons: ["\uf0f3", "\uf017", "\uf0ea"]     // bell, clock, clipboard
        counts: [view.notifs.length, 0, ClipboardStore.entries.length]
        tab: view.tab
        animated: view.animated
        onSelected: name => {
            const next = tabs.indexOf(name);
            if (next === view.tab)
                return;
            view.animated = true;
            view.direction = Math.sign(next - view.tab);
            view.tab = next;
            list.contentY = 0;
            appear.restart();
        }
    }

    Column {
        // ---------- Properties ----------
        id: top
        visible: view.tab === 0
        anchors {
            top: tabBar.bottom
            topMargin: 14
            left: tabBar.left
            right: tabBar.right
        }
        spacing: 14
        // ---------- Properties ----------

        // ---------- Number ----------
        Item {
            width: parent.width
            height: number.height

            SettingsText {
                id: number
                x: 4
                text: view.notifs.length
                color: Theme.accent
                font.pixelSize: 44
                font.weight: Font.Bold
            }

            Column {
                anchors {
                    right: parent.right
                    rightMargin: 4
                    verticalCenter: parent.verticalCenter
                }
                spacing: 4

                SettingsText {
                    anchors.right: parent.right
                    text: view.notifs.length === 1 ? "message" : "messages"
                    font.pixelSize: Theme.fontSizeLarge
                    font.weight: Font.Bold
                }

                SettingsText {
                    anchors.right: parent.right
                    text: view.groups.size === 0 ? "all quiet"
                        : "from " + view.groups.size + (view.groups.size === 1 ? " app" : " apps")
                    color: Theme.textMuted
                }
            }
        }
        // ---------- Number ----------

        // ---------- Tiles ----------
        Row {
            id: tiles
            readonly property real tileWidth: (width - 3 * view.gap) / 4
            width: parent.width
            spacing: view.gap

            QuickTile {
                width: tiles.tileWidth
                icon: on ? "\uf1f6" : "\uf0f3"
                label: "Silent"
                on: Config.notifications.doNotDisturb
                onClicked: NotificationService.toggleDnd()
            }

            QuickTile {
                width: tiles.tileWidth
                icon: on ? "\uf028" : "\uf026"
                label: "Sound"
                on: NotificationService.soundOn
                // Without a chosen sound there is nothing to turn on.
                onClicked: {
                    if (Config.notifications.sound === "")
                        view.settingsRequested();
                    else
                        Config.notifications.soundMuted = on;
                }
            }

            QuickTile {
                width: tiles.tileWidth
                icon: "\uf013"
                label: "Settings"
                onClicked: view.settingsRequested()
            }

            QuickTile {
                width: tiles.tileWidth
                icon: "\uf1f8"
                label: "Clear"
                enabled: view.notifs.length > 0
                onClicked: {
                    for (const notif of [...view.notifs])
                        notif.dismiss();
                }
            }

            HoverGlide {}
        }
        // ---------- Tiles ----------

        // ---------- Do Not Disturb ----------
        DndCard {
            visible: Config.notifications.doNotDisturb
            width: parent.width
        }
        // ---------- Do Not Disturb ----------
    }
    // ---------- Tabs ----------

    // ---------- Groups ----------
    Flickable {
        id: list
        visible: view.tab === 0
        anchors {
            top: top.bottom
            topMargin: 14
            bottom: today.visible ? today.top : parent.bottom
            bottomMargin: today.visible ? 14 : view.padding
            left: top.left
            right: top.right
        }
        clip: true
        contentHeight: column.height
        boundsBehavior: Flickable.StopAtBounds
        transform: Translate { id: slide }

        Column {
            id: column
            width: parent.width
            spacing: view.gap

            Repeater {
                model: ScriptModel {
                    values: [...view.groups.keys()]
                }

                NotificationGroup {
                    required property string modelData
                    width: column.width
                    notifs: view.groups.get(modelData) ?? []
                    timeTextFor: view.timeTextFor
                    onTypingStarted: view.typingStarted()
                }
            }
        }
    }

    // The new page comes from the side of its tab.
    ParallelAnimation {
        id: appear
        NumberAnimation { targets: [list, screenTime, clipboard]; property: "opacity"; from: 0; to: 1; duration: 200 }
        NumberAnimation {
            targets: [slide, screenTimeSlide, clipboardSlide]
            property: "x"
            from: 24 * view.direction
            to: 0
            duration: 260
            easing.type: Easing.OutCubic
        }
    }
    // ---------- Groups ----------

    // ---------- Screen Time ----------
    // Only exists while it is shown, so nothing is measured otherwise.
    Loader {
        id: screenTime
        active: view.tab === 1
        anchors {
            top: tabBar.bottom
            topMargin: 14
            bottom: parent.bottom
            bottomMargin: view.padding
            left: tabBar.left
            right: tabBar.right
        }
        transform: Translate { id: screenTimeSlide }
        sourceComponent: ScreenTimeToday {
            onOpened: view.windowShown()
            onSettingsRequested: view.screenTimeRequested()
        }
    }
    // ---------- Screen Time ----------

    // ---------- Clipboard ----------
    QuickClipboard {
        id: clipboard
        visible: view.tab === 2
        anchors {
            top: tabBar.bottom
            topMargin: 14
            bottom: parent.bottom
            bottomMargin: view.padding
            left: tabBar.left
            right: tabBar.right
        }
        transform: Translate { id: clipboardSlide }
    }
    // ---------- Clipboard ----------

    // ---------- Today ----------
    NotificationQuiet {
        id: today
        visible: view.tab === 0
        anchors {
            bottom: parent.bottom
            bottomMargin: view.padding
            left: top.left
            right: top.right
        }
        height: contentHeight
        interactive: false
        opacity: todayMouse.containsMouse ? 0.8 : 1
    }

    MouseArea {
        id: todayMouse
        anchors.fill: today
        visible: today.visible
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: view.statsRequested()
    }
    // ---------- Today ----------

    // ---------- Nothing ----------
    NotificationQuiet {
        bell: true
        visible: view.tab === 0 && view.notifs.length === 0
        anchors.centerIn: list
        width: list.width
        height: Math.min(contentHeight, list.height)
        interactive: false
        opacity: 0.6
    }
    // ---------- Nothing ----------
}
