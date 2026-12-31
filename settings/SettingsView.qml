// SettingsView.qml
// Content of the settings window: sidebar on the left, selected page on the
// right. Knows no specific page, everything comes from SettingsRegistry.

// ---------- Imports ----------
import QtQuick
import qs
import qs.settings
import qs.settings.controls
// ---------- Imports ----------

Rectangle {
    // ---------- Properties ----------
    id: view
    // ---------- Properties ----------

    // ---------- Options ----------
    readonly property int padding: 16
    // ---------- Options ----------

    // ---------- State ----------
    property int currentIndex: 0
    readonly property SettingsPage currentPage: SettingsRegistry.pages[currentIndex] ?? null
    property int currentPart: 0         // tab of a page with parts
    readonly property bool hasParts: (currentPage?.parts.length ?? 0) > 0
    // The page or the part of it that is visible
    readonly property SettingsPage shown: hasParts ? currentPage.parts[currentPart] ?? null : currentPage
    // ---------- State ----------

    // ---------- Open ----------
    // Shows a page by its title, or the page with that section.
    function open(title) {
        const leafOf = page => SettingsRegistry.leavesOf(page)
            .findIndex(leaf => leaf.title === title || leaf.sections.includes(title));
        let index = pages.findIndex(page => leafOf(page) >= 0);
        const part = index >= 0 ? leafOf(pages[index]) : 0;
        if (index < 0)
            index = pages.findIndex(page => page.title === title);
        currentPart = part;
        currentIndex = Math.max(0, index);
        // The section has its position only after the page is laid out.
        if (index >= 0 && shown.sections.includes(title))
            Qt.callLater(jumpTo, title);
    }

    readonly property var pages: SettingsRegistry.pages

    function showPage(index, part = 0) {
        field.text = "";
        finder.stop();
        settled.stop();
        currentPart = part;
        currentIndex = index;
    }
    // ---------- Open ----------

    // ---------- Search ----------
    readonly property bool searching: field.text.trim() !== ""

    SettingsSearch {
        id: search
        query: field.text
    }

    Shortcut {
        sequences: [StandardKey.Find]
        onActivated: field.focusInput()
    }

    Component.onCompleted: field.focusInput()

    function showEntry(entry) {
        showPage(entry.page, entry.part);
        jump.stop();
        clickedSection = "";
        if (entry.text === shown.title && entry.section === "")
            scroller.contentY = 0;
        else
            finder.look(entry);
    }

    // Some parts of a page only appear when their data has arrived, so it is
    // tried again for a moment.
    Timer {
        id: finder
        property var entry: null
        property int tries: 0
        interval: 60
        repeat: true

        function look(wanted) {
            entry = wanted;
            tries = 0;
            restart();
        }

        onTriggered: {
            tries++;
            const target = view.findEntry(entry);
            if (target) {
                stop();
                view.reveal(target);
            } else if (tries > 40) {
                stop();
            }
        }
    }

    function findItem(root, matches) {
        for (const child of root.children) {
            const found = matches(child) ? child : findItem(child, matches);
            if (found)
                return found;
        }
        return null;
    }

    function findEntry(entry) {
        const page = loader.item;
        if (!page)
            return null;
        const part = entry.section === "" ? page
            : findItem(page, item => item.title === entry.section);
        const target = part && findItem(part, item =>
            // Entries without a section are the title of one.
            (entry.section === "" ? item.title === entry.text
                : item.label === entry.text || item.text === entry.text)
            && (entry.keys.length === 0 || item.keys?.join() === entry.keys.join()));
        if (!target)
            return null;
        // It may be in another tab of the page.
        const tab = page.tab;
        for (let index = 0; !target.visible && tab !== undefined && index < 5; index++)
            page.tab = index;
        if (target.visible)
            return target;
        if (tab !== undefined)
            page.tab = tab;
        return null;
    }

    function reveal(target) {
        settled.target = target;
        settled.restart();
    }

    // Tabs and arriving data move the parts of a page, so wait for its layout.
    Timer {
        id: settled
        property Item target: null
        interval: 120
        onTriggered: {
            if (!target)
                return;
            const y = target.mapToItem(loader, 0, 0).y;
            jump.to = Math.max(0, Math.min(y - scroller.height / 3, scroller.contentHeight - scroller.height));
            jump.restart();
            marker.mark(target);
        }
    }
    // ---------- Search ----------

    // ---------- Groups ----------
    property var collapsedGroups: []

    // One item per group or ungrouped page, each with the indexes of its pages
    readonly property var sidebarItems: {
        const items = [];
        SettingsRegistry.pages.forEach((page, index) => {
            const known = page.group !== "" && items.find(item => item.group === page.group);
            if (known)
                known.pages.push(index);
            else
                items.push({ group: page.group, pages: [index] });
        });
        return items;
    }

    function toggleGroup(group) {
        collapsedGroups = collapsedGroups.includes(group)
            ? collapsedGroups.filter(name => name !== group) : [...collapsedGroups, group];
    }

    implicitWidth: 1200
    implicitHeight: 760
    color: Theme.bg
    // ---------- Groups ----------

    // ---------- Sidebar ----------
    Rectangle {
        // ---------- Properties ----------
        id: sidebar
        anchors {
            top: parent.top
            bottom: parent.bottom
            left: parent.left
            margins: view.padding
        }
        width: 250
        radius: Theme.corner(28)
        color: Theme.surface
        // ---------- Properties ----------

        // ---------- Search ----------
        SearchField {
            id: field
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 12
            }
            onMoved: step => {
                results.currentIndex = Math.max(0, Math.min(results.count - 1, results.currentIndex + step));
            }
            onAccepted: results.chooseCurrent()
        }
        // ---------- Search ----------

        // ---------- Categories ----------
        // Scrolls if the window is too low for all pages.
        Flickable {
            // ---------- Properties ----------
            id: sidebarScroller
            // ---------- Properties ----------
            // ---------- Anchors ----------
            anchors {
                top: field.bottom
                topMargin: 4
                bottom: parent.bottom
                left: parent.left
                right: parent.right
                leftMargin: 12
                rightMargin: 12
                bottomMargin: 12
            }
            // ---------- Anchors ----------
            // ---------- Properties ----------
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            contentHeight: sidebarList.height
            // ---------- Properties ----------

            // ---------- Sidebar List ----------
            Column {
                id: sidebarList
                width: sidebarScroller.width
                spacing: 4

                Repeater {
                    model: view.sidebarItems

                    Column {
                        id: item
                        required property var modelData
                        readonly property bool expanded: !view.collapsedGroups.includes(modelData.group)
                        width: parent.width

                        // ---------- Group Header ----------
                        SidebarGroup {
                            visible: item.modelData.group !== ""
                            width: parent.width
                            title: item.modelData.group
                            expanded: item.expanded
                            // Closed: the group stands in for its selected page.
                            selected: !item.expanded && item.modelData.pages.includes(view.currentIndex)
                            onClicked: view.toggleGroup(item.modelData.group)
                        }
                        // ---------- Group Header ----------

                        // ---------- Pages ----------
                        Item {
                            id: pageArea
                            width: parent.width
                            height: item.expanded ? pageList.height : 0
                            clip: true

                            Behavior on height {
                                NumberAnimation { duration: 200; easing.type: Easing.InOutCubic }
                            }

                            Column {
                                id: pageList
                                width: parent.width
                                spacing: 2

                                Repeater {
                                    model: item.modelData.pages

                                    SidebarEntry {
                                        required property int modelData
                                        width: pageList.width
                                        title: SettingsRegistry.pages[modelData].title
                                        subtitle: SettingsRegistry.pages[modelData].subtitle
                                        icon: SettingsRegistry.pages[modelData].icon
                                        selected: modelData === view.currentIndex
                                        onClicked: view.showPage(modelData)
                                    }
                                }

                                HoverGlide {}
                            }
                        }
                        // ---------- Pages ----------
                    }
                }
            }
            // ---------- Sidebar List ----------
        }
        // ---------- Categories ----------
    }
    // ---------- Sidebar ----------

    // ---------- Heading ----------
    Text {
        id: heading
        anchors {
            top: parent.top
            topMargin: view.padding + 12
            left: sidebar.right
            leftMargin: view.padding + 8
        }
        text: view.searching ? "Search" : view.currentPage?.title ?? ""
        color: Theme.text
        font.family: Theme.fontMono
        font.pixelSize: 24
        font.weight: Font.Bold
    }
    // ---------- Heading ----------

    // ---------- Sections ----------
    // Every titled card or section of the page becomes a tab, unless the page
    // has parts: then those are the tabs.
    readonly property var sections: loader.item
        ? [...loader.item.children].filter(child =>
            (child instanceof SettingsCard || child instanceof SettingsSection)
            && child.title !== "" && child.visible)
        : []
    // Mostly only useful if the page is too long to be visible at once.
    readonly property bool showTabs: !searching && (hasParts || sections.length > 1
        && ((shown?.keepTabs ?? false)
            || loader.height > height - heading.y - heading.height - padding * 2))

    // The clicked section stays selected until the user scrolls. Otherwise the
    // last ones could never be active, because the page ends before they reach
    // the top.
    property string clickedSection: ""
    readonly property string currentSection: {
        if (clickedSection !== "")
            return clickedSection;
        const passed = sections.filter(card => card.y <= scroller.contentY + 40);
        return passed.length > 0 ? passed[passed.length - 1].title : "";
    }

    function jumpTo(title) {
        const card = sections.find(section => section.title === title);
        if (!card)
            return;
        scroller.cancelFlick();
        clickedSection = title;
        scrollToClicked();
        card.flash();
    }

    function scrollToClicked() {
        const card = sections.find(section => section.title === clickedSection);
        if (!card)
            return;
        jump.to = Math.max(0, Math.min(card.y, scroller.contentHeight - scroller.height));
        jump.restart();
    }

    NumberAnimation {
        id: jump
        target: scroller
        property: "contentY"
        duration: 260
        easing.type: Easing.OutCubic
    }
    // ---------- Sections ----------

    // ---------- Tabs ----------
    Row {
        id: tabs
        visible: view.showTabs
        anchors {
            top: heading.bottom
            topMargin: 14
            left: scroller.left
        }
        height: visible ? implicitHeight : 0
        spacing: 6

        Repeater {
            model: view.hasParts ? view.currentPage.parts.map(part => part.title)
                : view.sections.map(card => card.title)

            SettingsButton {
                required property string modelData
                required property int index
                text: modelData
                icon: (view.hasParts ? view.currentPage.parts[index]?.icon : view.sections[index]?.icon) ?? ""
                selected: view.hasParts ? index === view.currentPart : modelData === view.currentSection
                onClicked: view.hasParts ? view.showPage(view.currentIndex, index) : view.jumpTo(modelData)
            }
        }
    }
    // ---------- Tabs ----------

    // ---------- Search Results ----------
    SearchResults {
        id: results
        visible: view.searching
        anchors {
            top: heading.bottom
            topMargin: 14
            bottom: parent.bottom
            left: sidebar.right
            right: parent.right
            leftMargin: view.padding
            rightMargin: view.padding
        }
        model: search.results
        onChosen: entry => view.showEntry(entry)
    }

    SettingsText {
        visible: view.searching && results.count === 0
        anchors {
            top: results.top
            left: heading.left
        }
        text: "Nothing found"
        color: Theme.textMuted
    }
    // ---------- Search Results ----------

    // ---------- Page Content (scrollable) ----------
    Flickable {
        // ---------- Properties ----------
        id: scroller
        visible: !view.searching
        // ---------- Properties ----------
        // ---------- Anchors ----------
        anchors {
            top: view.showTabs ? tabs.bottom : heading.bottom
            topMargin: 14
            bottom: parent.bottom
            left: sidebar.right
            right: parent.right
            leftMargin: view.padding
            rightMargin: view.padding
        }
        // ---------- Anchors ----------
        // ---------- Properties ----------
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentWidth: width
        contentHeight: loader.height + view.padding
        // ---------- Properties ----------
        // ---------- Handlers ----------
        // The page grew, e.g. because its data arrived: now the chosen section
        // may reach the top.
        onContentHeightChanged: Qt.callLater(view.scrollToClicked)
        onMovementStarted: {
            jump.stop();
            view.clickedSection = "";
        }
        // ---------- Handlers ----------

        // ---------- Page Loader ----------
        Loader {
            id: loader
            width: scroller.width
            sourceComponent: view.shown ? view.shown.content : null
            onLoaded: {
                jump.stop();
                view.clickedSection = "";
                scroller.contentY = 0;
            }
        }
        // ---------- Page Loader ----------

        // ---------- Found Setting ----------
        // Outline that fades out
        Rectangle {
            id: marker
            color: "transparent"
            radius: Theme.corner(14)
            border.width: 2
            border.color: Theme.accent
            opacity: 0

            function mark(target) {
                const place = target.mapToItem(loader, 0, 0);
                x = Math.max(0, place.x - 8);
                y = place.y - 2;
                width = Math.min(target.width + 16, loader.width - x);
                height = target.height + 4;
                fade.restart();
            }

            NumberAnimation {
                id: fade
                target: marker
                property: "opacity"
                from: 1
                to: 0
                duration: 2200
                easing.type: Easing.InCubic
            }
        }
        // ---------- Found Setting ----------
    }
    // ---------- Page Content (scrollable) ----------
}
