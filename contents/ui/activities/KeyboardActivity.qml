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
    subtitle: i18n("Keyboard layout")
    autoCloseMs: app.settings.ongoingPopupMs
    visualComponent: Component {
        Rectangle {
            radius: height / 2
            color: Theme.sea

            PlasmaLabel {
                anchors.centerIn: parent
                text: provider.layouts.shortName.toUpperCase()
                color: Theme.ink
                font.pixelSize: Math.min(Theme.fontSmall, 22 / Math.max(1, text.length))
                font.weight: Font.Bold
            }
        }
    }
    expandedSize: Qt.size(Math.max(240, Math.min(360, Math.ceil(nameMetrics.advanceWidth) + 2 * Theme.padding + 44 + 12 + 8)), 76)
    expandedComponent: Component {
        KeyboardLayoutExpanded {
            layouts: provider.layouts
        }
    }

    readonly property TextMetrics nameMetrics: TextMetrics {
        font.family: provider.metrics.font.family
        font.pixelSize: Theme.fontLarge
        font.weight: Font.DemiBold
        text: provider.layouts.longName
    }
}
