// SettingsView.qml
// Content of the settings window: sidebar on the left, selected page on the
// right. Knows no specific page, everything comes from SettingsRegistry.

import QtQuick
import qs
import qs.settings
import qs.settings.controls

Rectangle {
    id: view

    // ---------- Options ----------
    readonly property int padding: 16

    // ---------- State ----------
    property int currentIndex: 0
    readonly property SettingsPage currentPage: SettingsRegistry.pages[currentIndex] ?? null

    // ---------- Open ----------
    // Shows a page by its title, or the page with that section.
    function open(title) {
        const index = pages.findIndex(page => page.title === title || page.sections.includes(title));
        currentIndex = Math.max(0, index);
        // The section has its position only after the page is laid out.
        if (index >= 0 && pages[index].title !== title)
            Qt.callLater(jumpTo, title);
    }

    readonly property var pages: SettingsRegistry.pages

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

    // ---------- Sidebar ----------
    Rectangle {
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

        Column {
            anchors {
                fill: parent
                margins: 12
            }
            spacing: 6

            Repeater {
                model: view.sidebarItems

                Column {
                    id: item
                    required property var modelData
                    readonly property bool expanded: !view.collapsedGroups.includes(modelData.group)
                    width: parent.width

                    // ---------- Group Header ----------
                    SidebarEntry {
                        visible: item.modelData.group !== ""
                        width: parent.width
                        title: item.modelData.group
                        icon: SettingsRegistry.groupIcons[item.modelData.group] ?? "\uf07b"
                        isGroup: true
                        expanded: item.expanded
                        // Closed: the group stands in for its selected page.
                        selected: !item.expanded && item.modelData.pages.includes(view.currentIndex)
                        onClicked: view.toggleGroup(item.modelData.group)
                    }

                    // ---------- Pages ----------
                    Item {
                        id: pageArea
                        readonly property int indent: item.modelData.group !== "" ? 18 : 0
                        width: parent.width
                        height: item.expanded ? pageList.height : 0
                        clip: true

                        Behavior on height {
                            NumberAnimation { duration: 200; easing.type: Easing.InOutCubic }
                        }

                        Column {
                            id: pageList
                            x: pageArea.indent
                            width: parent.width - x
                            topPadding: item.modelData.group !== "" ? 4 : 0
                            spacing: 4

                            Repeater {
                                model: item.modelData.pages

                                SidebarEntry {
                                    required property int modelData
                                    width: pageList.width
                                    title: SettingsRegistry.pages[modelData].title
                                    icon: SettingsRegistry.pages[modelData].icon
                                    selected: modelData === view.currentIndex
                                    onClicked: view.currentIndex = modelData
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ---------- Heading ----------
    Text {
        id: heading
        anchors {
            top: parent.top
            topMargin: view.padding + 12
            left: sidebar.right
            leftMargin: view.padding + 8
        }
        text: view.currentPage ? view.currentPage.title : ""
        color: Theme.text
        font.family: Theme.fontMono
        font.pixelSize: 24
        font.weight: Font.Bold
    }

    // ---------- Sections ----------
    // Every titled card or section of the page becomes a tab.
    readonly property var sections: loader.item
        ? [...loader.item.children].filter(child =>
            (child instanceof SettingsCard || child instanceof SettingsSection)
            && child.title !== "" && child.visible)
        : []
    // Only useful if the page is too long to be visible at once.
    readonly property bool showTabs: sections.length > 1
        && loader.height > height - heading.y - heading.height - padding * 2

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

    // ---------- Section Tabs ----------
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
            model: view.sections.map(card => card.title)

            SettingsButton {
                required property string modelData
                text: modelData
                selected: modelData === view.currentSection
                onClicked: view.jumpTo(modelData)
            }
        }
    }

    // ---------- Page Content (scrollable) ----------
    Flickable {
        id: scroller
        anchors {
            top: view.showTabs ? tabs.bottom : heading.bottom
            topMargin: 14
            bottom: parent.bottom
            left: sidebar.right
            right: parent.right
            leftMargin: view.padding
            rightMargin: view.padding
        }
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentWidth: width
        contentHeight: loader.height + view.padding
        // The page grew, e.g. because its data arrived: now the chosen section
        // may reach the top.
        onContentHeightChanged: Qt.callLater(view.scrollToClicked)
        onMovementStarted: {
            jump.stop();
            view.clickedSection = "";
        }

        Loader {
            id: loader
            width: scroller.width
            sourceComponent: view.currentPage ? view.currentPage.content : null
            onLoaded: {
                jump.stop();
                view.clickedSection = "";
                scroller.contentY = 0;
            }
        }
    }
}
