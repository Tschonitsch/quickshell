// PlayerChoice.qml
// Media player the user picked in the dashboard, the same one for all monitors
// and the quick menu. Kept until Quickshell restarts.
pragma Singleton

import Quickshell

Singleton {
    property string name: ""            // D-Bus name, empty: choose by itself
}
