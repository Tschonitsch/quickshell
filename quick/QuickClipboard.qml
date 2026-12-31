// QuickClipboard.qml
// The last copied texts. A click copies one again. The buttons at the top switch
// between three designs:
//   focus   the newest one large, the older ones numbered below
//   tiles   two columns with several lines of each text
//   groups  sorted into colors, links, paths and texts

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.config
import qs.quick
import qs.settings.controls
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: card
    signal copied()
    readonly property int padding: 14
    readonly property string design: Config.notifications.clipboardDesign
    radius: Theme.corner(20)
    color: Theme.surface
    // ---------- Properties ----------

    // ---------- Title ----------
    Item {
        id: head
        x: card.padding
        y: 10
        width: parent.width - 2 * card.padding
        height: 32

        SettingsText {
            anchors.verticalCenter: parent.verticalCenter
            text: "Clipboard"
            font.weight: Font.Bold
        }

        Row {
            anchors.right: parent.right
            spacing: 4

            Repeater {
                model: [
                    { name: "focus", icon: "\uf2d0" },
                    { name: "tiles", icon: "\uf009" },
                    { name: "groups", icon: "\uf0ca" }
                ]

                SettingsButton {
                    required property var modelData
                    text: modelData.icon
                    fontFamily: Theme.fontIcon
                    selected: modelData.name === "focus"
                        ? card.design !== "tiles" && card.design !== "groups"
                        : card.design === modelData.name
                    onClicked: Config.notifications.clipboardDesign = modelData.name
                }
            }

            SettingsButton {
                visible: ClipboardStore.entries.length > 0
                text: "Clear"
                onClicked: ClipboardStore.clear()
            }
        }
    }

    SettingsText {
        visible: ClipboardStore.entries.length === 0
        anchors.centerIn: body
        text: "Nothing copied yet"
        color: Theme.textMuted
    }
    // ---------- Title ----------

    // ---------- Texts ----------
    Loader {
        anchors {
            top: head.bottom
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: 10
        }
        id: body
        sourceComponent: card.design === "tiles" ? tiles
            : card.design === "groups" ? groups : focused
    }
    // ---------- Texts ----------

    // ---------- Focus ----------
    Component {
        // ---------- Properties ----------
        id: focused
        // ---------- Properties ----------

        // ---------- Newest ----------
        Item {
            // ---------- Newest ----------
            ClipboardEntry {
                // ---------- Properties ----------
                id: newest
                visible: value !== ""
                value: ClipboardStore.entries[0] ?? ""
                width: parent.width
                height: 170
                base: Theme.surfaceHi
                cornerRemove: true
                // ---------- Properties ----------
                // ---------- On Copied ----------
                onCopied: card.copied()
                // ---------- On Copied ----------

                // ---------- Newest Preview ----------
                Rectangle {
                    x: 8
                    y: 12
                    width: 4
                    height: parent.height - 24
                    radius: 2
                    color: Theme.accent
                }
                // ---------- Newest Preview ----------

                // ---------- Preview Text ----------
                SettingsText {
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        bottom: info.top
                        margins: 10
                        leftMargin: 22
                        rightMargin: 34
                        bottomMargin: 2
                    }
                    text: newest.value.slice(0, 500).trim()
                    wrapMode: Text.Wrap
                    elide: Text.ElideRight
                    clip: true
                }
                // ---------- Preview Text ----------

                // ---------- Color Sample ----------
                Rectangle {
                    visible: newest.kind === "Color"
                    anchors {
                        right: parent.right
                        bottom: parent.bottom
                        margins: 10
                    }
                    width: 56
                    height: 56
                    radius: Theme.corner(14)
                    color: visible ? newest.swatch : "transparent"
                }
                // ---------- Color Sample ----------

                // ---------- Info ----------
                SettingsText {
                    id: info
                    anchors {
                        left: parent.left
                        leftMargin: 22
                        bottom: parent.bottom
                        bottomMargin: 8
                    }
                    text: newest.kind + " · " + newest.value.length
                        + (newest.value.length === 1 ? " character" : " characters")
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeBadge
                }
                // ---------- Info ----------
            }
            // ---------- Newest ----------

            // ---------- View ----------
            ListView {
                // ---------- Properties ----------
                id: view
                anchors {
                    top: newest.bottom
                    topMargin: 6
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                // ---------- Properties ----------
                // ---------- Scroll to Newest ----------
                // A new copy is at the start, so show that.
                Connections {
                    target: ClipboardStore
                    function onCurrentChanged() {
                        Qt.callLater(view.positionViewAtBeginning);
                    }
                }
                // ---------- Scroll to Newest ----------
                // ---------- Older ----------
                model: ScriptModel {
                    values: ClipboardStore.entries.slice(1)
                }
                // ---------- Older ----------

                // ---------- Older ----------
                delegate: ClipboardEntry {
                    id: older
                    required property string modelData
                    required property int index
                    value: modelData
                    width: ListView.view.width
                    height: 30
                    onCopied: card.copied()

                    SettingsText {
                        id: number
                        x: 8
                        width: 22
                        anchors.verticalCenter: parent.verticalCenter
                        text: older.index + 2
                        color: Theme.accent
                        font.pixelSize: Theme.fontSizeBadge
                        font.weight: Font.Bold
                    }

                    Rectangle {
                        id: dot
                        visible: older.kind === "Color"
                        anchors {
                            left: number.right
                            verticalCenter: parent.verticalCenter
                        }
                        width: visible ? 14 : 0
                        height: 14
                        radius: Theme.corner(7)
                        color: visible ? older.swatch : "transparent"
                    }

                    SettingsText {
                        anchors {
                            left: dot.right
                            leftMargin: dot.visible ? 8 : 0
                            right: parent.right
                            rightMargin: 34
                            verticalCenter: parent.verticalCenter
                        }
                        text: older.line
                        elide: Text.ElideRight
                        color: Theme.textDim
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
                // ---------- Older ----------
            }
            // ---------- View ----------
        }
        // ---------- Newest ----------
    }
    // ---------- Focus ----------

    // ---------- Tiles ----------
    Component {
        // ---------- Properties ----------
        id: tiles
        // ---------- Properties ----------

        // ---------- Tile Grid ----------
        GridView {
            // ---------- Properties ----------
            id: grid
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            cellWidth: width / 2
            cellHeight: 120
            // ---------- Properties ----------
            // ---------- Store Changes ----------
            Connections {
                target: ClipboardStore
                function onCurrentChanged() {
                    Qt.callLater(grid.positionViewAtBeginning);
                }
            }
            // ---------- Store Changes ----------
            // ---------- Cell ----------
            model: ScriptModel {
                values: ClipboardStore.entries
            }
            // ---------- Cell ----------

            // ---------- Cell ----------
            delegate: Item {
                // ---------- Properties ----------
                id: cell
                required property string modelData
                width: GridView.view.cellWidth
                height: GridView.view.cellHeight
                // ---------- Properties ----------

                // ---------- Tile ----------
                ClipboardEntry {
                    id: tile
                    value: cell.modelData
                    anchors.fill: parent
                    anchors.margins: 3
                    base: Theme.surfaceHi
                    cornerRemove: true
                    border.width: current ? 2 : 0
                    border.color: Theme.accent
                    onCopied: card.copied()

                    SettingsText {
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            bottom: label.top
                            margins: 10
                            bottomMargin: 2
                        }
                        text: tile.value.slice(0, 300).trim()
                        wrapMode: Text.Wrap
                        elide: Text.ElideRight
                        clip: true
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    Row {
                        id: label
                        anchors {
                            left: parent.left
                            bottom: parent.bottom
                            margins: 10
                            bottomMargin: 8
                        }
                        spacing: 6

                        Rectangle {
                            visible: tile.kind === "Color"
                            anchors.verticalCenter: parent.verticalCenter
                            width: 14
                            height: 14
                            radius: Theme.corner(7)
                            color: visible ? tile.swatch : "transparent"
                        }

                        SettingsText {
                            visible: tile.kind !== "Color"
                            text: tile.icon
                            color: Theme.accent
                            font.family: Theme.fontIcon
                            font.pixelSize: Theme.fontSizeBadge
                        }

                        SettingsText {
                            text: tile.kind
                            color: Theme.textMuted
                            font.pixelSize: Theme.fontSizeBadge
                        }
                    }
                }
                // ---------- Tile ----------
            }
            // ---------- Cell ----------
        }
        // ---------- Tile Grid ----------
    }
    // ---------- Tiles ----------

    // ---------- Groups ----------
    Component {
        // ---------- Properties ----------
        id: groups
        // ---------- Properties ----------

        // ---------- Flick ----------
        Flickable {
            // ---------- Properties ----------
            id: flick
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            contentHeight: sections.height
            // ---------- Properties ----------
            // ---------- Store Changes ----------
            Connections {
                target: ClipboardStore
                function onCurrentChanged() {
                    flick.contentY = 0;
                }
            }
            // ---------- Store Changes ----------

            // ---------- Of Kind ----------
            function ofKind(kind) {
                return ClipboardStore.entries.filter(text => ClipboardStore.kind(text) === kind);
            }
            // ---------- Of Kind ----------

            // ---------- Sections ----------
            Column {
                // ---------- Properties ----------
                id: sections
                width: parent.width
                spacing: 12
                // ---------- Properties ----------

                // ---------- Color Palette ----------
                // Colors as a palette
                Column {
                    visible: colors.count > 0
                    width: parent.width
                    spacing: 4

                    SettingsText {
                        x: 4
                        text: "Colors"
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Font.Bold
                    }

                    Grid {
                        width: parent.width
                        columns: 3
                        spacing: 6

                        Repeater {
                            id: colors
                            model: ScriptModel {
                                values: flick.ofKind("Color")
                            }

                            ClipboardEntry {
                                id: sample
                                required property string modelData
                                value: modelData
                                width: (sections.width - 12) / 3
                                height: 76
                                base: Theme.surfaceHi
                                cornerRemove: true
                                border.width: current ? 2 : 0
                                border.color: Theme.accent
                                onCopied: card.copied()

                                Rectangle {
                                    x: 6
                                    y: 6
                                    width: parent.width - 12
                                    height: 44
                                    radius: Theme.corner(10)
                                    color: sample.swatch || "transparent"
                                }

                                SettingsText {
                                    anchors {
                                        left: parent.left
                                        right: parent.right
                                        bottom: parent.bottom
                                        margins: 6
                                    }
                                    horizontalAlignment: Text.AlignHCenter
                                    text: sample.line
                                    elide: Text.ElideRight
                                    font.pixelSize: Theme.fontSizeBadge
                                }
                            }
                        }
                    }
                }
                // ---------- Color Palette ----------

                // ---------- Lists ----------
                // Everything else as lists
                Repeater {
                    // ---------- Properties ----------
                    model: [
                        { kind: "Link", title: "Links" },
                        { kind: "Path", title: "Paths" },
                        { kind: "Text", title: "Texts" }
                    ]
                    // ---------- Properties ----------

                    // ---------- Section ----------
                    Column {
                        id: section
                        required property var modelData
                        visible: rows.count > 0
                        width: sections.width
                        spacing: 2

                        SettingsText {
                            x: 4
                            text: section.modelData.title
                            color: Theme.textMuted
                            font.pixelSize: Theme.fontSizeSmall
                            font.weight: Font.Bold
                        }

                        Repeater {
                            id: rows
                            model: ScriptModel {
                                values: flick.ofKind(section.modelData.kind)
                            }

                            ClipboardEntry {
                                id: row
                                required property string modelData
                                value: modelData
                                width: section.width
                                height: 36
                                onCopied: card.copied()

                                SettingsText {
                                    id: mark
                                    x: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: row.icon
                                    color: Theme.accent
                                    font.family: Theme.fontIcon
                                    font.pixelSize: Theme.fontSizeSmall
                                }

                                SettingsText {
                                    anchors {
                                        left: parent.left
                                        leftMargin: 34
                                        right: parent.right
                                        rightMargin: 34
                                        verticalCenter: parent.verticalCenter
                                    }
                                    text: row.line
                                    elide: Text.ElideRight
                                    font.pixelSize: Theme.fontSizeSmall
                                }
                            }
                        }
                    }
                    // ---------- Section ----------
                }
                // ---------- Lists ----------
            }
            // ---------- Sections ----------
        }
        // ---------- Flick ----------
    }
    // ---------- Groups ----------
}
