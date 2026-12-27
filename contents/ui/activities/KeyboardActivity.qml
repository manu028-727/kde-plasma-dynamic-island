import QtQuick
import ".."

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
            color: "#1b1b25"
            border.color: "#3d3d50"
            border.width: 1

            PlasmaLabel {
                anchors.centerIn: parent
                text: provider.layouts.shortName.toUpperCase()
                color: "#e2e2ed"
                font.pixelSize: Math.max(8, Math.min(11, parent.height * 0.42))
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
