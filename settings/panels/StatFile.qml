// StatFile.qml
// Reads small status files from /proc and /sys on demand.

// ---------- Imports ----------
import Quickshell.Io
// ---------- Imports ----------

FileView {
    // ---------- Properties ----------
    blockAllReads: true
    printErrors: false
    // ---------- Properties ----------

    // ---------- Read and Number ----------
    function read() {
        if (path === "")
            return "";
        reload();
        return text().trim();
    }

    // -1 if the file is missing or empty
    function number() {
        const content = read();
        return content === "" ? -1 : Number(content);
    }
    // ---------- Read and Number ----------
}
