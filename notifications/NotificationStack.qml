// NotificationStack.qml
// Animated stack of popup cards, newest on top. Cards that leave "popups"
// slide out first and are removed afterwards.

// ---------- Imports ----------
import QtQuick
import Quickshell
import qs
import qs.notifications
// ---------- Imports ----------

Column {
    // ---------- Properties ----------
    id: stack
    // ---------- Properties ----------

    // ---------- Interface ----------
    property var popups: []             // newest first
    property int defaultTimeout: 5000
    signal expired(var notif)
    signal opened(var notif, var card)
    // ---------- Interface ----------

    // ---------- Cards ----------
    // Everything on screen, including cards that are still sliding out.
    property var cards: []

    function addNewCards() {
        const added = stack.popups.filter(notif => !stack.cards.includes(notif));
        if (added.length > 0)
            stack.cards = [...added, ...stack.cards];
    }

    function removeCard(notif) {
        stack.cards = stack.cards.filter(other => other !== notif);
    }

    onPopupsChanged: addNewCards()
    Component.onCompleted: addNewCards()
    // ---------- Cards ----------

    // ---------- Layout ----------
    // A column always uses the real card heights, so the gaps stay equal even
    // when several cards arrive at once.
    spacing: 8
    move: Transition {
        NumberAnimation {
            property: "y"
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    Repeater {
        // ---------- Slot ----------
        model: ScriptModel {
            values: stack.cards
        }
        // ---------- Slot ----------

        // ---------- Slot ----------
        Item {
            id: slot
            required property var modelData
            readonly property bool leaving: !stack.popups.includes(modelData)
            width: stack.width
            height: card.implicitHeight

            NotificationCard {
                id: card
                x: stack.width
                border.width: Theme.borderWidth
                border.color: Theme.border
                notif: slot.modelData
                enabled: !slot.leaving
                autoExpire: !slot.leaving
                defaultTimeout: stack.defaultTimeout
                onExpired: stack.expired(slot.modelData)
                onOpened: stack.opened(slot.modelData, card)
            }

            // Keeps the notification alive until its card has slid out.
            RetainableLock {
                object: slot.modelData
                locked: true
            }

            // ---------- Slide In and Out ----------
            NumberAnimation {
                id: slideIn
                target: card
                property: "x"
                to: 0
                duration: 240
                easing.type: Easing.OutCubic
                running: true
            }

            NumberAnimation {
                id: slideOut
                target: card
                property: "x"
                to: stack.width
                duration: 200
                easing.type: Easing.InCubic
                onFinished: stack.removeCard(slot.modelData)
            }

            onLeavingChanged: {
                if (leaving) {
                    slideIn.stop();
                    slideOut.start();
                } else {
                    slideOut.stop();
                    slideIn.start();
                }
            }
            // ---------- Slide In and Out ----------
        }
        // ---------- Slot ----------
    }
    // ---------- Layout ----------
}
