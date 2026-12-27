import QtQuick
import ".."
import "../theme"

ActivityProvider {
    id: provider

    required property var app
    readonly property var layouts: app.keyboardLayouts

    key: "keyboard"
    active: layouts.announcing
    priority: 350
    title: layouts.longName
    subtitle: layouts.displayName
    autoCloseMs: app.settings.ongoingPopupMs
    visualComponent: Component {
        Rectangle {
            radius: Math.min(width, height) / 2
            color: Theme.tile
            border.color: Theme.edge
            border.width: 1

            PlasmaLabel {
                anchors.centerIn: parent
                text: provider.layouts.shortName.toUpperCase()
                color: Theme.text
                font.pixelSize: Math.max(Theme.fontTiny, Math.min(Theme.fontLabel, parent.height * 0.42))
                font.weight: Font.Bold
            }
        }
    }
    expandedComponent: Component {
        KeyboardLayoutExpanded {
            layouts: provider.layouts
        }
    }
}
