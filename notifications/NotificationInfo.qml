// NotificationInfo.qml
// What can be read from a notification: icon and name of its app and the file it
// is about, e.g. a screenshot or a download.

// ---------- Imports ----------
pragma Singleton

import QtCore
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.launcher
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: info
    // ---------- Properties ----------

    // ---------- App ----------
    // Quickshell also wraps file paths as image://icon/<path>. The icon provider
    // cannot load those, so the prefix is removed first.
    function image(source) {
        if (!source)
            return "";
        const name = source.replace(/^image:\/\/icon\//, "");
        if (name.startsWith("data:") || name.includes("://"))
            return name;
        return IconIndex.source(name);
    }

    function app(notif) {
        const name = notif?.desktopEntry || notif?.appName;
        return name ? DesktopEntries.heuristicLookup(name) : null;
    }

    function icon(notif) {
        // No icon sent along: the one of the matching app
        return image(notif?.appIcon) || IconIndex.source(app(notif)?.icon ?? "");
    }

    function appName(notif) {
        return notif?.appName || app(notif)?.name || "Unknown";
    }

    // Brings a window of the app to the front, if there is one.
    function focusApp(notif) {
        const wanted = app(notif)?.id;
        if (wanted)
            ToplevelManager.toplevels.values
                .find(window => DesktopEntries.heuristicLookup(window.appId)?.id === wanted)?.activate();
    }
    // ---------- App ----------

    // ---------- File ----------
    // Path of the file or folder the notification is about, empty without one.
    function path(notif) {
        if (!notif)
            return "";
        const sent = notif.hints["x-kde-urls"];
        const text = notif.summary + "\n" + notif.body;
        const url = [...(sent ?? [])].map(String).find(entry => entry.startsWith("file:///"))
            ?? text.match(/file:\/\/\/[^\s"'<>]+/)?.[0];
        if (url)
            return decodeURIComponent(url.slice(7));

        // Up to a file ending first, because names can contain spaces and quotes.
        const start = "(?:^|[\\s\"'>(])((?:~|/home|/tmp|/mnt|/run/media)/";
        const found = (text.match(new RegExp(start + "[^\\n\"<>]*?\\.\\w{2,5})(?=$|[\\s\"'<>),.])"))
            ?? text.match(new RegExp(start + "[^\\s\"'<>),]+)")))?.[1];
        if (found)
            return found.replace(/^~/, Quickshell.env("HOME"));

        // Browsers do not say where they saved a download.
        if (/download\w*\b.*\b(completed?|finished|done|abgeschlossen)|heruntergeladen/i.test(text))
            return decodeURIComponent(
                String(StandardPaths.writableLocation(StandardPaths.DownloadLocation)).replace("file://", ""));
        return "";
    }

    // Opens its folder with the file selected.
    function showInFolder(path) {
        const url = "file://" + path.split("/").map(encodeURIComponent).join("/").replace(/'/g, "%27");
        Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "org.freedesktop.FileManager1",
            "--object-path", "/org/freedesktop/FileManager1",
            "--method", "org.freedesktop.FileManager1.ShowItems", "['" + url + "']", ""]);
    }
    // ---------- File ----------
}
