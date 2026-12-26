// DashboardTimePlain.qml
// The screen time in the plain style: how long the computer was used today with
// one bar that has a part per program, below it a list of the programs. A click
// on one shows its window.

import QtQuick
import Quickshell
import qs
import qs.bar
import qs.bar.popouts
import qs.launcher
import qs.settings.controls

ScreenTimeView {
    id: page
    property int pointed: -1            // row below the mouse

    // ---------- Today ----------
    DashboardCard {
        id: today
        width: parent.width
        height: 96
        onClicked: page.settingsRequested()

        SettingsText {
            id: used
            text: page.duration(page.total)
            color: Theme.accent
            font.pixelSize: 30
            font.weight: Font.Bold
        }

        SettingsText {
            anchors {
                left: used.right
                leftMargin: 12
                baseline: used.baseline
            }
            text: "used today"
            color: Theme.textMuted
        }

        SettingsText {
            anchors {
                right: parent.right
                baseline: used.baseline
            }
            text: "on " + page.duration(ScreenTime.computerOn)
                + (ScreenTime.computerOn > 0
                    ? " · active " + Math.min(100, Math.round(page.total / ScreenTime.computerOn * 100)) + "%" : "")
                + " · uptime " + page.longDuration(ScreenTime.uptime)
            color: Theme.textMuted
        }

        Row {
            id: split
            anchors.bottom: parent.bottom
            width: parent.width
            height: 8
            spacing: 3

            Rectangle {
                visible: page.parts.length === 0
                width: split.width
                height: split.height
                radius: Theme.corner(height / 2)
                color: Theme.surfaceHi
            }

            Repeater {
                model: page.parts.length

                Rectangle {
                    required property int index
                    width: Math.max(height, (split.width - (page.parts.length - 1) * split.spacing)
                        * (page.parts[index]?.seconds ?? 0) / page.total)
                    height: split.height
                    radius: Theme.corner(height / 2)
                    color: page.ink(index)
                    opacity: page.pointed < 0 || page.pointed === index ? 1 : 0.3

                    Behavior on opacity {
                        NumberAnimation { duration: Theme.animMed }
                    }
                }
            }
        }
    }

    // ---------- Programs ----------
    Rectangle {
        anchors {
            top: today.bottom
            topMargin: page.spacing
            bottom: parent.bottom
            left: parent.left
            right: parent.right
        }
        radius: Theme.corner(20)
        color: Theme.surface

        SettingsText {
            visible: page.parts.length === 0
            anchors.centerIn: parent
            text: "Nothing used yet today"
            color: Theme.textMuted
        }

        Column {
            id: rows
            anchors {
                fill: parent
                margins: 6
            }

            Repeater {
                model: page.parts.length

                Rectangle {
                    id: row
                    required property int index
                    readonly property var entry: page.parts[index] ?? { id: "", name: "", seconds: 0 }
                    width: rows.width
                    height: Math.min(64, rows.height / 5)
                    radius: Theme.corner(14)
                    color: mouse.containsMouse ? Theme.surfaceHi : "transparent"

                    Behavior on color {
                        ColorAnimation { duration: Theme.animMed }
                    }

                    // ---------- Separator ----------
                    Rectangle {
                        visible: row.index > 0
                        x: 12
                        width: row.width - 24
                        height: 1
                        color: Theme.surfaceHi
                    }

                    // ---------- Icon ----------
                    Item {
                        id: symbol
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24
                        height: width

                        TintedIcon {
                            id: icon
                            anchors.centerIn: parent
                            size: 22
                            ink: page.ink(row.index)
                            // Steam installs the icons of its games under this name.
                            source: row.entry.id === "" ? ""
                                : IconIndex.source(DesktopEntries.heuristicLookup(row.entry.id)?.icon
                                    ?? row.entry.id.replace(/^steam_app_/, "steam_icon_"))
                        }

                        // Without an icon: a controller for games, otherwise a window
                        SettingsText {
                            anchors.centerIn: parent
                            visible: icon.status !== Image.Ready
                            text: row.entry.id === "" ? "\uf141" : /^steam_app_/.test(row.entry.id) ? "\uf11b" : "\uf2d0"
                            color: page.ink(row.index)
                            font.family: Theme.fontIcon
                            font.pixelSize: 18
                        }
                    }

                    // ---------- Name ----------
                    SettingsText {
                        id: title
                        anchors {
                            left: symbol.right
                            leftMargin: 14
                            verticalCenter: parent.verticalCenter
                        }
                        width: Math.min(implicitWidth, 240)
                        elide: Text.ElideRight
                        text: row.entry.name
                        textFormat: Text.PlainText
                    }

                    SettingsText {
                        anchors {
                            left: title.right
                            leftMargin: 10
                            right: share.left
                            rightMargin: 12
                            baseline: title.baseline
                        }
                        elide: Text.ElideRight
                        text: page.since(row.entry.id)
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    // ---------- Share of the Longest ----------
                    Rectangle {
                        id: share
                        anchors {
                            right: time.left
                            rightMargin: 16
                            verticalCenter: parent.verticalCenter
                        }
                        width: 200
                        height: 4
                        radius: Theme.corner(2)
                        color: Theme.surfaceHi

                        Rectangle {
                            width: parent.width * row.entry.seconds / page.longest
                            height: parent.height
                            radius: parent.radius
                            color: page.ink(row.index)
                        }
                    }

                    SettingsText {
                        id: time
                        anchors {
                            right: parent.right
                            rightMargin: 14
                            verticalCenter: parent.verticalCenter
                        }
                        width: 80
                        horizontalAlignment: Text.AlignRight
                        text: page.duration(row.entry.seconds)
                        font.weight: Font.Bold
                    }

                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.show(row.entry.id)
                        onContainsMouseChanged: {
                            if (containsMouse)
                                page.pointed = row.index;
                            else if (page.pointed === row.index)
                                page.pointed = -1;
                        }
                    }
                }
            }
        }
    }
}
