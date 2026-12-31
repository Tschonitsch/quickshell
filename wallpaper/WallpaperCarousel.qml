// WallpaperCarousel.qml
// Horizontal carousel: the selected wallpaper is large in the middle, the
// others get smaller towards both sides.

// ---------- Imports ----------
import QtQuick
import Quickshell.Widgets
import qs
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: carousel
    property var wallpapers: []
    property string currentPath: ""         // marked with a check
    property var favoriteIds: []
    property int selectedIndex: 0
    readonly property var selected: wallpapers[selectedIndex] ?? null
    signal applied(string path)
    signal favoriteToggled(var wallpaper)
    signal moved()                          // selected by the user
    // ---------- Properties ----------

    // ---------- Geometry ----------
    // Size of a tile by its distance to the middle, relative to the big tile
    readonly property var widthSteps: [1, 0.24, 0.16, 0.10, 0.06, 0.03]
    readonly property var heightSteps: [1, 0.86, 0.72, 0.58, 0.45, 0.32]
    readonly property int reach: widthSteps.length - 1
    readonly property real gap: 10
    // Room above and below
    readonly property real margin: 24
    // 16:9 and as large as possible, while all tiles still fit completely: the
    // big one in the middle plus every step on both sides.
    readonly property real bigWidth: {
        const steps = 1 + 2 * widthSteps.slice(1).reduce((sum, step) => sum + step, 0);
        const byWidth = (width - 2 * reach * gap) / steps;
        const byHeight = (height - 2 * margin) * 16 / 9;
        return Math.max(0, Math.min(byWidth, byHeight));
    }
    readonly property real bigHeight: bigWidth * 9 / 16

    // Distance of each step from the middle, so that all gaps are equal
    readonly property var offsets: {
        const result = [0];
        for (let step = 1; step <= reach; step++)
            result.push(result[step - 1] + gap
                + bigWidth * (widthSteps[step - 1] + widthSteps[step]) / 2);
        return result;
    }

    // Value between two steps, for positions in the middle of an animation
    function interpolate(steps, distance) {
        const lower = Math.min(Math.floor(distance), reach);
        const upper = Math.min(lower + 1, reach);
        return steps[lower] + (steps[upper] - steps[lower]) * (distance - lower);
    }
    // ---------- Geometry ----------

    // ---------- Selection ----------
    // Follows selectedIndex smoothly.
    property real position: 0

    function move(steps) {
        select(selectedIndex + steps);
    }

    function select(index) {
        selectedIndex = Math.max(0, Math.min(index, wallpapers.length - 1));
        slide.to = selectedIndex;
        slide.restart();
        moved();
    }

    // Without animation, e.g. after the list changed
    function jumpTo(index) {
        slide.stop();
        selectedIndex = Math.max(0, Math.min(index, wallpapers.length - 1));
        position = selectedIndex;
    }

    function applySelected() {
        if (selected)
            applied(selected.path);
    }

    NumberAnimation {
        id: slide
        target: carousel
        property: "position"
        duration: 320
        easing.type: Easing.OutCubic
    }
    // ---------- Selection ----------

    // ---------- Mouse Wheel ----------
    // Touchpads send many small steps, so they are added up.
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        orientation: Qt.Vertical
        property real collected: 0
        onWheel: event => {
            collected += event.angleDelta.y || event.angleDelta.x;
            const steps = Math.trunc(collected / 120);
            if (steps !== 0) {
                collected -= steps * 120;
                carousel.move(-steps);
            }
        }
    }

    // ---------- Tiles ----------
    // Only the tiles around the middle exist. A tile is reused for another
    // wallpaper once it leaves the visible range.

    Repeater {
        // ---------- Properties ----------
        model: carousel.reach * 2 + 1
        // ---------- Properties ----------

        // ---------- Tile ----------
        Item {
            // ---------- Properties ----------
            id: tile
            required property int index

            readonly property int slots: carousel.reach * 2 + 1
            // The wallpaper nearest to the middle that belongs to this slot
            readonly property int wallpaperIndex: {
                const first = Math.round(carousel.position) - carousel.reach;
                return first + (((index - first) % slots) + slots) % slots;
            }
            readonly property var wallpaper: carousel.wallpapers[wallpaperIndex] ?? null
            readonly property real offset: wallpaperIndex - carousel.position
            readonly property real distance: Math.abs(offset)
            readonly property bool isSelected: wallpaperIndex === carousel.selectedIndex
            // Large enough for its buttons, not still sliding in
            readonly property bool isCentered: isSelected && distance < 0.5
            readonly property bool isFavorite:
                wallpaper !== null && carousel.favoriteIds.includes(wallpaper.id)

            visible: wallpaper !== null
            width: carousel.bigWidth * carousel.interpolate(carousel.widthSteps, distance)
            height: carousel.bigHeight * carousel.interpolate(carousel.heightSteps, distance)
            x: carousel.width / 2 - width / 2
                + Math.sign(offset) * carousel.interpolate(carousel.offsets, distance)
            y: (carousel.height - height) / 2
            // The outermost step is invisible: tiles fade there and are swapped.
            opacity: Math.max(0, Math.min(1, carousel.reach - distance))
            // ---------- Properties ----------

            // ---------- Picture ----------
            ClippingRectangle {
                anchors.fill: parent
                radius: Theme.corner(Math.min(28, width / 2))
                // Main color until the picture is loaded
                color: tile.wallpaper?.color ?? Theme.surface

                Image {
                    // Constant size, so the picture is only cropped and not
                    // rescaled while the tile changes its width.
                    anchors.centerIn: parent
                    height: parent.height
                    width: Math.max(parent.width, height * 16 / 9)
                    source: tile.wallpaper
                        ? "file://" + tile.wallpaper.thumbnail.split("/").map(encodeURIComponent).join("/")
                        : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                    mipmap: true
                }

                // Side tiles are slightly darker, except under the mouse.
                Rectangle {
                    anchors.fill: parent
                    color: Theme.bg
                    opacity: mouse.containsMouse ? 0 : Math.min(1, tile.distance) * 0.35
                    Behavior on opacity {
                        enabled: !slide.running
                        NumberAnimation { duration: Theme.animMed }
                    }
                }
            }
            // ---------- Picture ----------

            // ---------- Current Wallpaper ----------
            Rectangle {
                visible: tile.isCentered && tile.wallpaper?.path === carousel.currentPath
                anchors {
                    top: parent.top
                    right: parent.right
                    margins: 14
                }
                width: 32
                height: 32
                radius: Theme.corner(16)
                color: Theme.accent

                Text {
                    anchors.centerIn: parent
                    text: "\uf00c"
                    color: Theme.accentText
                    font.family: Theme.fontIcon
                    font.pixelSize: 14
                }
            }
            // ---------- Current Wallpaper ----------

            // ---------- Click ----------
            // The middle applies the wallpaper, a side tile moves there.
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (tile.isSelected)
                        carousel.applySelected();
                    else
                        carousel.select(tile.wallpaperIndex);
                }
            }
            // ---------- Click ----------

            // ---------- Favorite ----------
            // A button on the selected tile, only a mark on the side tiles.
            // Declared last, so it gets the click instead of the tile.
            Rectangle {
                id: heart
                visible: tile.isCentered || (tile.isFavorite && tile.width > 50)
                anchors {
                    top: parent.top
                    left: parent.left
                    margins: tile.isCentered ? 14 : 10
                }
                width: tile.isCentered ? 36 : 28
                height: width
                radius: Theme.corner(width / 2)
                color: heartMouse.containsMouse ? Theme.surfaceHi : Theme.surface

                Text {
                    anchors.centerIn: parent
                    // Filled or outlined heart
                    text: tile.isFavorite ? "\uf004" : "\uf08a"
                    color: tile.isFavorite ? Theme.accent : Theme.text
                    font.family: Theme.fontIcon
                    font.pixelSize: tile.isCentered ? 17 : 13
                }

                MouseArea {
                    id: heartMouse
                    anchors.fill: parent
                    enabled: tile.isCentered
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: carousel.favoriteToggled(tile.wallpaper)
                }
            }
            // ---------- Favorite ----------
        }
        // ---------- Tile ----------
    }
    // ---------- Tiles ----------
    // ---------- Mouse Wheel ----------
}
