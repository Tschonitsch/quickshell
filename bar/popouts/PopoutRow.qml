// PopoutRow.qml
// Label on the left, value on the right, optionally an icon before the label.
// Hidden while the value is unknown.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: row
    property string icon                // optional
    property string label
    property string value
    property color valueColor: Theme.text

    visible: value !== ""
    width: parent ? parent.width : implicitWidth
    implicitHeight: name.implicitHeight
    // ---------- Properties ----------

    // ---------- Icon ----------
    BarText {
        id: symbol
        visible: row.icon !== ""
        anchors.verticalCenter: name.verticalCenter
        width: 18
        horizontalAlignment: Text.AlignHCenter
        text: row.icon
        color: Theme.textMuted
    }
    // ---------- Icon ----------

    // ---------- Label ----------
    BarText {
        id: name
        x: symbol.visible ? symbol.width + 8 : 0
        width: Math.min(implicitWidth, row.width * 0.6 - x)
        elide: Text.ElideRight
        text: row.label
        color: Theme.textMuted
    }
    // ---------- Label ----------

    // ---------- Value ----------
    BarText {
        anchors {
            left: name.right
            leftMargin: 12
            right: parent.right
        }
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        text: row.value
        color: row.valueColor
    }
    // ---------- Value ----------
}
