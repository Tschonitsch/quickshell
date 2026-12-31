// PlayerChoice.qml
// Media player the user picked in the quick menu, the same one for all monitors. Kept until Quickshell restarts.
// ---------- Imports ----------
pragma Singleton

import Quickshell
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    property string name: ""            // D-Bus name, empty: choose by itself
    // ---------- Properties ----------
}
