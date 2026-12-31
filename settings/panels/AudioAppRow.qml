// AudioAppRow.qml
// One app that plays sound: icon, name, what it plays, volume and mute. In a
// narrow window the slider moves below.

// ---------- Imports ----------
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.launcher
import qs.settings.panels
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: row
    required property var node          // PwNode, has to be tracked

    readonly property bool narrow: width < 700
    readonly property var info: node.properties ?? {}
    // ---------- Properties ----------

    // ---------- Texts and Icon ----------
    // Apps call themselves differently, so several names are tried.
    readonly property var app: [info["application.icon-name"], info["application.process.binary"],
        info["application.name"], node.name].filter(name => name)
        .map(name => DesktopEntries.heuristicLookup(name)).find(entry => entry) ?? null
    readonly property string name: app?.name || info["application.name"] || node.description || node.name
    readonly property string media: info["media.name"] ?? ""
    readonly property string icon: IconIndex.source(app?.icon || info["application.icon-name"] || "")

    width: parent ? parent.width : implicitWidth
    implicitHeight: volume.y + volume.height
    // ---------- Texts and Icon ----------

    // ---------- App ----------
    Item {
        id: details
        width: row.narrow ? parent.width : 380
        height: 40

        IconImage {
            id: image
            visible: row.icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            implicitSize: 28
            source: row.icon
        }

        Text {
            visible: row.icon === ""
            anchors.centerIn: image
            text: "\uf001"
            color: Theme.textDim
            font.family: Theme.fontIcon
            font.pixelSize: 18
        }

        Column {
            anchors {
                left: image.right
                leftMargin: 14
                right: parent.right
                rightMargin: 14
                verticalCenter: parent.verticalCenter
            }
            spacing: 2

            Text {
                width: parent.width
                elide: Text.ElideRight
                text: row.name
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeNormal
            }

            Text {
                visible: text !== "" && text !== row.name
                width: parent.width
                elide: Text.ElideRight
                text: row.media
                textFormat: Text.PlainText
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }
    // ---------- App ----------

    // ---------- Volume ----------
    AudioVolume {
        id: volume
        x: row.narrow ? 0 : details.width
        y: row.narrow ? details.height + 6 : 0
        width: parent.width - x
        node: row.node
    }
    // ---------- Volume ----------
}
