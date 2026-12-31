// WallpaperView.qml
// Content of the wallpaper window: bar with favorites, colors, Matugen scheme
// and light/dark mode, carousel, details. The window itself is transparent.
//
// Keys: Left/Right or H/L select, Home/End jump, F marks as favorite,
//       Enter or Space applies, Escape closes the scheme list, then the window

// ---------- Imports ----------
import QtQuick
import qs
import qs.config
import qs.settings.controls
import qs.wallpaper
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: view

    signal closeRequested()

    focus: true
    // ---------- Properties ----------

    // ---------- Library ----------
    WallpaperLibrary {
        id: library
    }
    // ---------- Library ----------

    // ---------- Filter ----------
    // Color group, "favorites", or empty for all
    property string filter: ""

    readonly property var shown: {
        const list = filter === "" ? library.wallpapers
            : filter === "favorites" ? library.favorites
            : library.wallpapers.filter(entry => entry.group === filter);
        return library.sortedByColor(list);
    }

    // Keep the selected wallpaper when the list changes. Until the user moves,
    // the one on screen is selected.
    property string selectedPath: ""
    readonly property string wantedPath: selectedPath || library.current

    function restoreSelection() {
        carousel.jumpTo(Math.max(0, shown.findIndex(entry => entry.path === wantedPath)));
    }

    onWantedPathChanged: {
        if (selectedPath === "")
            restoreSelection();
    }

    function toggleFavorite(wallpaper) {
        if (!wallpaper)
            return;
        // Removed from the list on screen: continue with its neighbor.
        if (filter === "favorites") {
            const index = shown.indexOf(wallpaper);
            selectedPath = (shown[index + 1] ?? shown[index - 1])?.path ?? "";
        }
        library.toggleFavorite(wallpaper);
    }

    function apply(path) {
        library.apply(path);
    }
    // ---------- Filter ----------

    // ---------- Keyboard ----------
    Keys.onPressed: event => {
        switch (event.key) {
        case Qt.Key_Left:
        case Qt.Key_H:
            carousel.move(-1);
            break;
        case Qt.Key_Right:
        case Qt.Key_L:
            carousel.move(1);
            break;
        case Qt.Key_Home:
            carousel.select(0);
            break;
        case Qt.Key_End:
            carousel.select(view.shown.length - 1);
            break;
        case Qt.Key_F:
            if (!event.isAutoRepeat)
                view.toggleFavorite(carousel.selected);
            break;
        case Qt.Key_Escape:
            if (schemePicker.open)
                schemePicker.open = false;
            else
                view.closeRequested();
            break;
        case Qt.Key_Return:
        case Qt.Key_Enter:
        case Qt.Key_Space:
            if (!event.isAutoRepeat)
                carousel.applySelected();
            break;
        default:
            return;
        }
        event.accepted = true;
    }
    // ---------- Keyboard ----------

    // ---------- Close ----------
    // Empty areas look like the desktop, so a click there closes as well.
    MouseArea {
        anchors.fill: parent
        onClicked: view.closeRequested()
    }
    // ---------- Close ----------

    // ---------- Close the Scheme List ----------
    // Lies above the carousel and below the bar while the list is open.
    MouseArea {
        anchors.fill: parent
        z: 1
        enabled: schemePicker.open
        onClicked: schemePicker.open = false
    }
    // ---------- Close the Scheme List ----------

    // ---------- Bar ----------
    // The only background of the window. It takes on a hint of the selected
    // wallpaper's main color: a dark one below light text, a pale one below
    // dark text.
    Rectangle {
        // ---------- Properties ----------
        id: bar
        z: 2    // the scheme list hangs over the carousel
        anchors {
            top: parent.top
            horizontalCenter: parent.horizontalCenter
        }
        width: barContent.width + 24
        height: 52
        radius: Theme.corner(height / 2)
        readonly property bool isLight: Theme.bg.hslLightness > 0.5
        color: !carousel.selected ? Theme.bg
            : isLight ? Qt.tint(Theme.bg, Qt.alpha(carousel.selected.vivid, 0.2))
            : Qt.tint(Theme.bg, Qt.alpha(Qt.darker(carousel.selected.vivid, 2.8), 0.45))
        // ---------- Properties ----------

        // ---------- Catch Clicks ----------
        // Clicks between the buttons do not close.
        MouseArea {
            anchors.fill: parent
        }
        // ---------- Catch Clicks ----------

        // ---------- Color Fade ----------
        Behavior on color {
            ColorAnimation { duration: 350; easing.type: Easing.OutCubic }
        }
        // ---------- Color Fade ----------

        // ---------- Favorites, Colors, Scheme and Mode ----------
        Row {
            id: barContent
            anchors.centerIn: parent
            spacing: 6

            SettingsButton {
                text: "All " + library.wallpapers.length
                selected: view.filter === ""
                onClicked: view.filter = ""
            }

            ColorChip {
                name: "Favorites"
                icon: "\uf004"
                swatch: Theme.accent
                count: library.favorites.length
                selected: view.filter === "favorites"
                onClicked: view.filter = selected ? "" : "favorites"
            }

            Repeater {
                model: library.colorGroups

                ColorChip {
                    required property var modelData
                    visible: count > 0
                    name: modelData.name
                    swatch: modelData.color
                    count: library.wallpapers.filter(entry => entry.group === modelData.id).length
                    selected: view.filter === modelData.id
                    // A second click shows all colors again.
                    onClicked: view.filter = selected ? "" : modelData.id
                }
            }

            // ---------- Separator ----------
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: 20
                color: Theme.border
            }
            // ---------- Separator ----------

            // ---------- Matugen Scheme ----------
            SchemePicker {
                id: schemePicker
                schemes: Appearance.schemes
                current: Config.wallpaper.scheme
                background: bar.color
                onPicked: scheme => Appearance.setScheme(scheme)
            }
            // ---------- Matugen Scheme ----------

            // ---------- Light and Dark Mode ----------
            SettingsChoice {
                options: Appearance.modes
                value: Appearance.mode
                onSelected: value => Appearance.setMode(value)
            }
            // ---------- Light and Dark Mode ----------
        }
        // ---------- Favorites, Colors, Scheme and Mode ----------
    }
    // ---------- Bar ----------

    // ---------- Carousel ----------
    WallpaperCarousel {
        id: carousel
        anchors {
            top: bar.bottom
            bottom: details.top
            left: parent.left
            right: parent.right
        }
        wallpapers: view.shown
        currentPath: library.current
        favoriteIds: Config.wallpaper.favorites
        onFavoriteToggled: wallpaper => view.toggleFavorite(wallpaper)
        onApplied: path => view.apply(path)
        onMoved: view.selectedPath = selected?.path ?? ""
        onWallpapersChanged: view.restoreSelection()
    }
    // ---------- Carousel ----------

    // ---------- Empty or Loading ----------
    Text {
        anchors.centerIn: carousel
        visible: view.shown.length === 0
        text: library.loading ? "Loading wallpapers…"
            : view.filter === "favorites" ? "No favorites yet. Click the heart on a wallpaper."
            : "No wallpapers in " + library.folder
        color: Theme.text
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeLarge
        layer.enabled: true
        layer.effect: TextShadow {}
    }
    // ---------- Empty or Loading ----------

    // ---------- Details ----------
    Column {
        id: details
        anchors {
            bottom: parent.bottom
            bottomMargin: 12
            horizontalCenter: parent.horizontalCenter
        }
        width: parent.width / 2
        spacing: 6

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideMiddle
            text: carousel.selected?.name ?? " "
            textFormat: Text.PlainText
            layer.enabled: true
            layer.effect: TextShadow {}
            color: Theme.text
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeLarge
            font.weight: Font.DemiBold
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideMiddle
            text: carousel.selected
                ? [carousel.selected.folder, (carousel.selectedIndex + 1) + " / " + view.shown.length]
                    .filter(part => part !== "").join(" · ")
                : " "
            textFormat: Text.PlainText
            layer.enabled: true
            layer.effect: TextShadow {}
            color: Theme.textDim
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
        }
    }
    // ---------- Details ----------
}
