// ModelList.qml
// All models by provider. The chosen one is saved and used from then on.

import QtQuick
import qs
import qs.ai
import qs.config
import qs.settings.controls

Column {
    id: list
    signal picked()
    spacing: 14

    // ---------- Providers ----------
    readonly property var groups: [...new Set(ChatService.models.map(entry => entry.group))]

    Repeater {
        model: list.groups

        Column {
            id: group
            required property string modelData
            width: list.width
            spacing: 8

            Text {
                text: group.modelData
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
            }

            Flow {
                width: parent.width
                spacing: 6

                Repeater {
                    model: ChatService.models.filter(entry => entry.group === group.modelData)

                    SettingsButton {
                        required property var modelData
                        text: modelData.label
                        selected: modelData.id === ChatService.model
                        onClicked: {
                            Config.ai.model = modelData.id;
                            list.picked();
                        }
                    }
                }
            }
        }
    }

    // ---------- Nothing Found ----------
    Text {
        visible: list.groups.length === 0
        text: "No models found"
        color: Theme.textMuted
        font.family: Theme.fontMono
        font.pixelSize: Theme.fontSizeNormal
    }
}
