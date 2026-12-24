// PopoutRow.qml
// Label on the left, value on the right. Hidden while the value is unknown.

import QtQuick
import qs
import qs.bar

Item {
    id: row
    property string label
    property string value
    property color valueColor: Theme.text

    visible: value !== ""
    width: parent ? parent.width : implicitWidth
    implicitHeight: name.implicitHeight

    BarText {
        id: name
        width: Math.min(implicitWidth, row.width * 0.6)
        elide: Text.ElideRight
        text: row.label
        color: Theme.textMuted
    }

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
}
