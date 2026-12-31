// ScreenTimeToday.qml
// The screen time tab of the notification center: how long the computer was used
// today with one bar that has a part per program, below it a list of the
// programs. A click on one shows its window.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.bar
import qs.bar.popouts
import qs.launcher
import qs.settings.controls
// ---------- Imports ----------

ScreenTimeView {
    // ---------- Properties ----------
    id: page
    property int pointed: -1            // row below the mouse
    // ---------- Properties ----------

    // ---------- Today ----------
    DashboardCard {
        // ---------- Properties ----------
        id: today
        width: parent.width
        height: 118
        // ---------- Properties ----------
        // ---------- On Clicked ----------
        onClicked: page.settingsRequested()
        // ---------- On Clicked ----------

        // ---------- Used ----------
        SettingsText {
            id: used
            text: page.duration(page.total)
            color: Theme.accent
            font.pixelSize: 30
            font.weight: Font.Bold
        }
        // ---------- Used ----------

        // ---------- Settings Text: used today ----------
        SettingsText {
            anchors {
                left: used.right
                leftMargin: 12
                baseline: used.baseline
            }
            text: "used today"
            color: Theme.textMuted
        }
        // ---------- Settings Text: used today ----------

        // ---------- Computer On ----------
        SettingsText {
            anchors {
                top: used.bottom
                topMargin: 2
                left: parent.left
                right: parent.right
            }
            elide: Text.ElideRight
            text: "on " + page.duration(ScreenTime.computerOn)
                + (ScreenTime.computerOn > 0
                    ? " · active " + Math.min(100, Math.round(page.total / ScreenTime.computerOn * 100)) + "%" : "")
                + " · uptime " + page.longDuration(ScreenTime.uptime)
            color: Theme.textMuted
        }
        // ---------- Computer On ----------

        // ---------- Split ----------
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
        // ---------- Split ----------
    }
    // ---------- Today ----------

    // ---------- Programs ----------
    Rectangle {
        // ---------- Properties ----------
        anchors {
            top: today.bottom
            topMargin: page.spacing
            left: parent.left
            right: parent.right
        }
        height: Math.min(parent.height - today.height - page.spacing,
            12 + Math.max(1, page.parts.length) * 66)
        radius: Theme.corner(20)
        color: Theme.surface
        // ---------- Properties ----------

        // ---------- Settings Text: Nothing used yet today ----------
        SettingsText {
            visible: page.parts.length === 0
            anchors.centerIn: parent
            text: "Nothing used yet today"
            color: Theme.textMuted
        }
        // ---------- Settings Text: Nothing used yet today ----------

        // ---------- Rows ----------
        Column {
            // ---------- Properties ----------
            id: rows
            anchors {
                fill: parent
                margins: 6
            }
            // ---------- Properties ----------

            // ---------- Share Bar ----------
            Repeater {
                // ---------- Properties ----------
                model: page.parts.length
                // ---------- Properties ----------

                // ---------- Part ----------
                Rectangle {
                    // ---------- Properties ----------
                    id: row
                    required property int index
                    readonly property var entry: page.parts[index] ?? { id: "", name: "", seconds: 0 }
                    width: rows.width
                    height: Math.min(66, rows.height / page.parts.length)
                    radius: Theme.corner(14)
                    color: mouse.containsMouse ? Theme.surfaceHi : "transparent"
                    // ---------- Properties ----------

                    // ---------- Color Fade ----------
                    Behavior on color {
                        ColorAnimation { duration: Theme.animMed }
                    }
                    // ---------- Color Fade ----------

                    // ---------- Separator ----------
                    Rectangle {
                        visible: row.index > 0
                        x: 12
                        width: row.width - 24
                        height: 1
                        color: Theme.surfaceHi
                    }
                    // ---------- Separator ----------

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
                    // ---------- Icon ----------

                    // ---------- Name ----------
                    SettingsText {
                        id: title
                        anchors {
                            left: symbol.right
                            leftMargin: 14
                            right: time.left
                            rightMargin: 12
                            top: parent.top
                            topMargin: 9
                        }
                        elide: Text.ElideRight
                        text: row.entry.name
                        textFormat: Text.PlainText
                    }

                    SettingsText {
                        id: time
                        anchors {
                            right: parent.right
                            rightMargin: 14
                            baseline: title.baseline
                        }
                        text: page.duration(row.entry.seconds)
                        font.weight: Font.Bold
                    }
                    // ---------- Name ----------

                    // ---------- Share of the Longest ----------
                    Rectangle {
                        id: share
                        anchors {
                            left: title.left
                            right: time.right
                            top: title.bottom
                            topMargin: 5
                        }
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
                        anchors {
                            left: title.left
                            right: time.right
                            top: share.bottom
                            topMargin: 4
                        }
                        elide: Text.ElideRight
                        text: page.since(row.entry.id)
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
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
                    // ---------- Share of the Longest ----------
                }
                // ---------- Part ----------
            }
            // ---------- Share Bar ----------
        }
        // ---------- Rows ----------
    }
    // ---------- Programs ----------
}
