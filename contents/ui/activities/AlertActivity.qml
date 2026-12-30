import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

// Something short that has just happened, see system/Alerts.qml.
ActivityProvider {
    id: provider

    required property var app
    readonly property var alerts: app.alerts

    key: "alert"
    active: alerts.showing
    priority: 450
    title: alerts.title
    subtitle: alerts.subtitle
    accent: alerts.mood === "trouble" ? Theme.coral : alerts.mood === "attention" ? Theme.sand : Theme.mint
    autoCloseMs: 4000
    dismissable: true
    visualComponent: Component {
        Item {
            Rectangle {
                anchors.fill: parent
                visible: provider.alerts.progress < 0
                radius: height / 2
                color: provider.accent
            }

            Ring {
                anchors.fill: parent
                value: provider.alerts.progress
                color: provider.accent
            }

            Glyph {
                anchors.centerIn: parent
                name: provider.alerts.glyph
                size: Theme.px(provider.alerts.progress < 0 ? 15 : 12)
                weight: 2.2
                color: provider.alerts.progress < 0 ? Theme.ink : provider.accent
            }
        }
    }
    trailingWidth: alerts.shortText.length > 0 ? Math.ceil(textMetrics.advanceWidth) + 1 : 0
    trailingComponent: alerts.shortText.length > 0 ? detail : null
    // Wider for a long line, which says what is wrong.
    expandedSize: Qt.size(Math.max(Theme.px(300), Math.min(Theme.px(400), Math.ceil(lineMetrics.advanceWidth) + Theme.px(96))), Theme.px(76))
    expandedComponent: Component {
        NewsExpanded {
            glyph: provider.alerts.glyph
            title: provider.title
            subtitle: provider.subtitle
            progress: provider.alerts.progress
            accent: provider.accent
            filled: true
        }
    }

    readonly property Component detail: Component {
        PlasmaLabel {
            text: provider.alerts.shortText
            color: Theme.textMuted
            font.pixelSize: Theme.fontBody
            verticalAlignment: Text.AlignVCenter
        }
    }
    readonly property TextMetrics textMetrics: TextMetrics {
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontBody
        text: provider.alerts.shortText
    }
    readonly property TextMetrics lineMetrics: TextMetrics {
        font: provider.textMetrics.font
        text: provider.subtitle
    }

    function dismiss() {
        alerts.dismiss();
    }
}
