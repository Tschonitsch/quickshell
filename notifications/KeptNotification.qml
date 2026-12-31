// KeptNotification.qml
// Copy of a notification whose popup was clicked. The app or Quickshell removes
// the original after its action, this stays in the center. It has the same
// properties, but no actions any more.

// ---------- Imports ----------
import QtQuick
// ---------- Imports ----------

QtObject {
    // ---------- Properties ----------
    required property var record        // plain values, see NotificationService.keep()
    signal dismissed()

    readonly property bool kept: true
    readonly property int id: record.id
    readonly property string appName: record.appName
    readonly property string appIcon: record.appIcon
    readonly property string desktopEntry: record.desktopEntry
    readonly property string summary: record.summary
    readonly property string body: record.body
    readonly property string image: record.image
    readonly property int urgency: record.urgency
    readonly property var hints: ({ "x-kde-urls": record.urls })
    readonly property var actions: []
    readonly property bool hasInlineReply: false
    readonly property bool resident: false
    readonly property real expireTimeout: -1
    // ---------- Properties ----------

    // ---------- Dismiss ----------
    function dismiss() {
        dismissed();
    }
    // ---------- Dismiss ----------
}
