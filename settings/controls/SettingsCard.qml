// SettingsCard.qml
// Rounded card with a title. Children are stacked below each other.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: card
    property string title
    property string icon                 // optional, before the title
    default property alias content: rows.data

    width: parent ? parent.width : implicitWidth
    implicitHeight: rows.y + rows.implicitHeight + 16
    radius: Theme.corner(24)
    color: Theme.surface
    // ---------- Properties ----------

    // ---------- Highlight ----------
    // Briefly outlines the card, used when jumping to it from a tab.
    function flash() {
        fade.restart();
    }

    Rectangle {
        id: outline
        anchors.fill: parent
        radius: card.radius
        color: "transparent"
        border.width: 2
        border.color: Theme.accent
        opacity: 0

        NumberAnimation {
            id: fade
            target: outline
            property: "opacity"
            from: 1
            to: 0
            duration: 1200
            easing.type: Easing.InCubic
        }
    }
    // ---------- Highlight ----------

    // ---------- Title ----------
    Text {
        id: heading
        x: 20
        y: 16
        text: card.icon ? card.icon + "  " + card.title : card.title
        color: Theme.accent
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeNormal
        font.weight: Font.Bold
    }
    // ---------- Title ----------

    // ---------- Rows ----------
    Column {
        id: rows
        x: 20
        y: heading.y + heading.height + 10
        width: card.width - 40
        spacing: 10
    }
    // ---------- Rows ----------
}
