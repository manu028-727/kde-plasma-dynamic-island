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
            color: Theme.accent

            PlasmaLabel {
                anchors.centerIn: parent
                text: provider.layouts.shortName.toUpperCase()
                color: Theme.ink
                font.pixelSize: Math.max(1, Math.min(Theme.fontSmall, Theme.px(22) / Math.max(1, text.length)))
                font.weight: Font.Bold
            }
        }
    }
    expandedSize: Qt.size(Math.max(Theme.px(240), Math.min(Theme.px(360), Math.ceil(nameMetrics.advanceWidth) + 2 * Theme.padding + Theme.px(64))), Theme.px(76))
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
