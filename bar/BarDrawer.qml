// BarDrawer.qml
// Icon that reveals more content while the mouse is over it.

import QtQuick

Item {
    id: drawer
    default property alias content: row.data
    property alias head: headSlot.data
    property bool headFirst: true       // content opens to the right of the icon
    property bool headMoves: false      // icon travels outwards with the content
    property bool keepOpen: false       // e.g. while a menu is open
    property bool open: false
    readonly property int duration: 320

    implicitWidth: headSlot.width + reveal.width
    implicitHeight: parent ? parent.height : 29

    // ---------- Hover ----------
    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (hovered) {
                closeDelay.stop();
                openDelay.restart();
            } else {
                openDelay.stop();
                closeDelay.restart();
            }
        }
    }

    // Not on every short touch, e.g. on the way to something else
    Timer {
        id: openDelay
        interval: 80
        onTriggered: drawer.open = true
    }

    // Short delay, so the drawer survives leaving it for a moment.
    Timer {
        id: closeDelay
        interval: 200
        onTriggered: drawer.open = hover.hovered || drawer.keepOpen
    }

    onKeepOpenChanged: {
        if (!keepOpen)
            closeDelay.restart();
    }

    // ---------- Icon ----------
    Item {
        id: headSlot
        x: drawer.headFirst ? 0 : reveal.width
        width: childrenRect.width
        height: parent.height
    }

    // ---------- Content ----------
    Item {
        id: reveal
        x: drawer.headFirst ? headSlot.width : 0
        width: drawer.open ? row.implicitWidth : 0
        height: parent.height
        clip: true

        Behavior on width {
            NumberAnimation { duration: drawer.duration; easing.type: Easing.InOutCubic }
        }

        Row {
            id: row
            // Pushed out as a whole: attached to the edge that moves
            x: drawer.headFirst !== drawer.headMoves ? reveal.width - width : 0
            height: parent.height
        }
    }
}
