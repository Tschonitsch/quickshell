// NotificationCenterView.qml
// Content of the notification center, built like the quick menu on the other
// side: tabs for new and older ones, how many there are, tiles, and below them
// the notifications in groups per app, the newest group first.

import QtQuick
import Quickshell
import qs
import qs.bar.popouts
import qs.config
import qs.notifications
import qs.quick
import qs.settings.controls

Item {
    id: view

    // ---------- Interface ----------
    property var notifs: []             // newest first
    property var timeTextFor: id => ""
    property var isEarlier: id => false
    signal settingsRequested()
    signal typingStarted()              // a reply needs the keyboard

    readonly property int padding: 16
    readonly property int gap: 10
    implicitWidth: 480

    // ---------- Tabs ----------
    readonly property var fresh: notifs.filter(notif => !isEarlier(notif.id))
    readonly property var earlier: notifs.filter(notif => isEarlier(notif.id))
    readonly property var shown: tab === 0 ? fresh : earlier
    property int tab: 0
    property bool animated: false       // not while it is being built

    // Never opens on an empty page while there is something on the other.
    Component.onCompleted: {
        if (fresh.length === 0 && earlier.length > 0)
            tab = 1;
    }

    readonly property var groups: {
        const found = new Map();
        for (const notif of shown) {
            const name = NotificationInfo.appName(notif);
            found.set(name, [...(found.get(name) ?? []), notif]);
        }
        return found;
    }

    TabBar {
        id: tabBar
        x: view.padding
        y: view.padding - 6
        width: parent.width - 2 * view.padding
        tabs: ["Inbox", "Earlier"]
        icons: ["\uf0f3", "\uf1da"]       // bell, history
        counts: [view.fresh.length, view.earlier.length]
        tab: view.tab
        animated: view.animated
        onSelected: name => {
            view.animated = true;
            view.tab = tabs.indexOf(name);
            list.contentY = 0;
            appear.restart();
        }
    }

    Column {
        id: top
        anchors {
            top: tabBar.bottom
            topMargin: 14
            left: tabBar.left
            right: tabBar.right
        }
        spacing: 14

        // ---------- Number ----------
        Item {
            width: parent.width
            height: number.height

            SettingsText {
                id: number
                x: 4
                text: view.shown.length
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
                    text: (view.tab === 0 ? "new " : "older ") + (view.shown.length === 1 ? "message" : "messages")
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
                enabled: view.shown.length > 0
                onClicked: {
                    for (const notif of [...view.shown])
                        notif.dismiss();
                }
            }
        }

        // ---------- Do Not Disturb ----------
        DndCard {
            visible: Config.notifications.doNotDisturb
            width: parent.width
        }
    }

    // ---------- Groups ----------
    Flickable {
        id: list
        anchors {
            top: top.bottom
            topMargin: 14
            bottom: parent.bottom
            bottomMargin: view.padding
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
        NumberAnimation { target: list; property: "opacity"; from: 0; to: 1; duration: 200 }
        NumberAnimation {
            target: slide
            property: "x"
            from: view.tab === 0 ? -24 : 24
            to: 0
            duration: 260
            easing.type: Easing.OutCubic
        }
    }

    // ---------- Nothing ----------
    Column {
        anchors.centerIn: list
        visible: view.shown.length === 0
        spacing: 12

        SettingsText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "\uf0f3"
            color: Theme.surfaceHi
            font.family: Theme.fontIcon
            font.pixelSize: 64
        }

        SettingsText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: view.tab === 0 ? "Nothing new" : "Nothing older than an hour"
            color: Theme.textMuted
        }
    }
}
