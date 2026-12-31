// ToolsButton.qml
// Tools for screenshots, recordings and colors, in the panel below.

// ---------- Imports ----------
import QtQuick
import qs
import qs.bar.popouts
// ---------- Imports ----------

BarButton {
    // ---------- Properties ----------
    id: tools

    text: "\uf0ad"
    pixelSize: Theme.fontSizeBar + 2
    textWidth: 18
    color: popouts?.open && popouts.source === tools ? Theme.accent : Theme.textDim
    details: panel
    // ---------- Properties ----------

    // ---------- Panel ----------
    Component {
        id: panel

        ToolsPopout {
            onDone: tools.popouts.close()
        }
    }
    // ---------- Panel ----------
}
