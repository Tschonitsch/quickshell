// BarGroup.qml
// Buttons of the bar that belong together, on a shared rounded background.

// ---------- Imports ----------
import QtQuick
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: group
    default property alias content: row.data

    implicitWidth: row.width
    // ---------- Properties ----------

    // ---------- Bar Pill ----------
    BarPill {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
    }
    // ---------- Bar Pill ----------

    // ---------- Content Row ----------
    Row {
        id: row
        height: parent.height
    }
    // ---------- Content Row ----------
}
