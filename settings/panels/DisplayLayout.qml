// DisplayLayout.qml
// Small picture of how the monitors are arranged. A click selects one, dragging
// moves it; it then sticks to the closest edge of another one.

// ---------- Imports ----------
import QtQuick
import qs
import qs.settings.controls
import qs.settings.panels
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: layout
    property string selected
    signal picked(string name)

    implicitHeight: 230
    // ---------- Properties ----------

    // ---------- Scale ----------
    readonly property var shown: DisplayStore.monitors.filter(entry =>
        DisplayStore.draft[entry.name] && !DisplayStore.draft[entry.name].disabled)
    readonly property rect bounds: {
        let left = Infinity, top = Infinity, right = -Infinity, bottom = -Infinity;
        for (const entry of shown) {
            const values = DisplayStore.draft[entry.name];
            const size = DisplayStore.sizeOf(values);
            left = Math.min(left, values.x);
            top = Math.min(top, values.y);
            right = Math.max(right, values.x + size.width);
            bottom = Math.max(bottom, values.y + size.height);
        }
        return shown.length > 0 ? Qt.rect(left, top, right - left, bottom - top) : Qt.rect(0, 0, 1, 1);
    }
    readonly property real ratio: Math.min(width / bounds.width, height / bounds.height)
    readonly property real offsetX: (width - bounds.width * ratio) / 2
    readonly property real offsetY: (height - bounds.height * ratio) / 2
    // ---------- Scale ----------

    // ---------- Monitors ----------
    Repeater {
        // ---------- Properties ----------
        model: layout.shown.map(entry => entry.name)
        // ---------- Properties ----------

        // ---------- Tile ----------
        Rectangle {
            // ---------- Properties ----------
            id: tile
            required property string modelData
            readonly property var values: DisplayStore.draft[modelData]
            readonly property size area: values ? DisplayStore.sizeOf(values) : Qt.size(1, 1)
            readonly property bool current: layout.selected === modelData
            property point moved: Qt.point(0, 0)

            x: layout.offsetX + ((values?.x ?? 0) - layout.bounds.x) * layout.ratio + 2 + moved.x
            y: layout.offsetY + ((values?.y ?? 0) - layout.bounds.y) * layout.ratio + 2 + moved.y
            z: mouse.pressed ? 1 : 0
            width: area.width * layout.ratio - 4
            height: area.height * layout.ratio - 4
            radius: Theme.corner(12)
            color: current ? Qt.tint(Theme.surfaceHi, Qt.alpha(Theme.accent, 0.25)) : Theme.surfaceHi
            border.width: current ? 2 : 0
            border.color: Theme.accent
            // ---------- Properties ----------

            // ---------- Color Fade ----------
            Behavior on color {
                ColorAnimation { duration: Theme.animMed }
            }
            // ---------- Color Fade ----------

            // ---------- Monitor Labels ----------
            Column {
                anchors.centerIn: parent
                spacing: 4

                SettingsText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "\uf108"
                    color: tile.current ? Theme.accent : Theme.text
                    font.family: Theme.fontIcon
                    font.pixelSize: 20
                }

                SettingsText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: tile.modelData
                    font.weight: Font.Bold
                }

                SettingsText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: tile.values?.mode.split("@")[0] ?? ""
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
            // ---------- Monitor Labels ----------

            // ---------- Mouse ----------
            MouseArea {
                id: mouse
                property point start
                anchors.fill: parent
                preventStealing: true       // the page would scroll otherwise
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                onPressed: event => {
                    start = mapToItem(layout, event.x, event.y);
                    layout.picked(tile.modelData);
                }
                onPositionChanged: event => {
                    if (DisplayStore.trying || layout.shown.length < 2)
                        return;
                    const now = mapToItem(layout, event.x, event.y);
                    tile.moved = Qt.point(now.x - start.x, now.y - start.y);
                }
                onReleased: {
                    // Copied, because "moved" itself is only a reference
                    const wayX = tile.moved.x;
                    const wayY = tile.moved.y;
                    tile.moved = Qt.point(0, 0);
                    if (Math.hypot(wayX, wayY) > 6)
                        DisplayStore.drop(tile.modelData, tile.values.x + wayX / layout.ratio,
                            tile.values.y + wayY / layout.ratio);
                }
                onCanceled: tile.moved = Qt.point(0, 0)
            }
            // ---------- Mouse ----------
        }
        // ---------- Tile ----------
    }
    // ---------- Monitors ----------
}
