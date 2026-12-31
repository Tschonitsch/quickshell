// QuickTiles.qml
// The tiles of the quick menu, three in a row. While "editing" their order is
// changed by dragging them. The last one takes the rest of its row, so no gap
// stays. Which tiles are there is chosen with them: the others wait in "others".

// ---------- Imports ----------
import QtQuick
import qs.config
import qs.settings.controls
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: grid
    property real tileWidth
    property int gap
    property bool editing: false
    property bool adding: false         // the other tiles are offered
    // ---------- Properties ----------
    // ---------- Handlers ----------
    onEditingChanged: {
        if (!editing)
            adding = false;
    }
    onVisibleChanged: {
        if (!visible)
            editing = false;
    }
    // ---------- Handlers ----------
    // ---------- Properties ----------
    readonly property int columns: 3
    readonly property int tileHeight: 60
    readonly property var tiles: Array.from(children).filter(child => !!child.name)
    // ---------- Properties ----------

    // ---------- Choice and Order ----------
    readonly property var others: tiles.filter(tile => tile.available && !Config.bar.quickTiles.includes(tile.name))

    function add(name) {
        glide.release();
        Config.bar.quickTiles = [...Config.bar.quickTiles, name];
    }

    function remove(name) {
        glide.release();
        Config.bar.quickTiles = Array.from(Config.bar.quickTiles).filter(other => other !== name);
    }

    // The chosen ones, also those this computer cannot use.
    readonly property var ordered: Array.from(Config.bar.quickTiles)
        .map(name => tiles.find(tile => tile.name === name)).filter(tile => !!tile)
    property var dragged: null
    property var preview: []            // the shown ones while one is dragged
    readonly property var shown: dragged ? preview : ordered.filter(tile => tile.available)

    implicitHeight: Math.ceil(shown.length / columns) * (tileHeight + gap) - gap

    function arrange() {
        shown.forEach((tile, index) => {
            if (tile === dragged)
                return;
            const column = index % columns;
            const left = column * (tileWidth + gap);
            // Not from tile.x, which is still on its way there.
            tile.width = index === shown.length - 1 ? width - left : tileWidth;
            tile.x = left;
            tile.y = Math.floor(index / columns) * (tileHeight + gap);
        });
    }

    onShownChanged: arrange()
    onWidthChanged: arrange()
    onTileWidthChanged: arrange()
    Component.onCompleted: {
        for (const tile of tiles) {
            tile.listed = Qt.binding(() => Config.bar.quickTiles.includes(tile.name));
            tile.removed.connect(() => grid.remove(tile.name));
            tile.editing = Qt.binding(() => grid.editing);
            tile.picked.connect(() => grid.pick(tile));
            tile.moved.connect((x, y) => grid.move(x, y));
            tile.dropped.connect(keep => grid.drop(keep));
        }
        arrange();
    }
    // ---------- Choice and Order ----------

    // ---------- Dragging ----------
    function pick(tile) {
        preview = shown;
        glide.release();
        dragged = tile;
        tile.z = 2;
        tile.width = tileWidth;
    }

    // Where the dragged tile is now, the others make room for it.
    function move(x, y) {
        if (!dragged)
            return;
        dragged.x = Math.max(0, Math.min(width - dragged.width, x));
        dragged.y = Math.max(0, Math.min(height - dragged.height, y));
        const column = Math.min(columns - 1, Math.floor((dragged.x + dragged.width / 2) / (tileWidth + gap)));
        const row = Math.floor((dragged.y + dragged.height / 2) / (tileHeight + gap));
        const to = Math.min(preview.length - 1, row * columns + column);
        if (to === preview.indexOf(dragged))
            return;
        const next = preview.filter(tile => tile !== dragged);
        next.splice(to, 0, dragged);
        preview = next;
    }

    function drop(keep) {
        const tile = dragged;
        if (!tile)
            return;
        if (keep) {
            // Those not shown keep their places.
            let at = 0;
            Config.bar.quickTiles = ordered.map(other => (other.available ? preview[at++] : other).name);
        }
        dragged = null;
        tile.z = 0;
        arrange();
    }

    HoverGlide {
        id: glide
        held: grid.dragged !== null
    }
    // ---------- Dragging ----------
}
