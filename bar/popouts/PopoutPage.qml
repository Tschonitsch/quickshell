// PopoutPage.qml
// Common look of all bar popouts: icon and title on top, rows below.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: page
    property string title
    property string icon
    property bool keepOpen: false       // e.g. while a slider is moved
    default property alias content: rows.data

    width: 280
    spacing: 12
    // ---------- Properties ----------

    // ---------- Title ----------
    Row {
        spacing: 10

        BarText {
            anchors.verticalCenter: parent.verticalCenter
            text: page.icon
            font.pixelSize: 18
        }

        BarText {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, page.width - 32)
            elide: Text.ElideRight
            text: page.title
            color: Theme.text
            font.pixelSize: Theme.fontSizeLarge
            font.weight: Font.DemiBold
        }
    }
    // ---------- Title ----------

    // ---------- Rows ----------
    Column {
        id: rows
        width: parent.width
        spacing: 8
    }
    // ---------- Rows ----------
}
