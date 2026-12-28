import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

// The volume or a brightness, for a moment after it has changed: a slim bar in the pill.
ActivityProvider {
    id: provider

    required property var app
    readonly property var levels: app.levels

    key: "level"
    active: app.settings.levelActivityEnabled && levels.showing
    priority: 500
    title: levels.title
    subtitle: levels.text
    compactText: ""
    accent: levels.muted ? Theme.textFaint : levels.percent > 100 ? Theme.sand : Theme.text
    autoCloseMs: 1600
    visualComponent: Component {
        Rectangle {
            radius: height / 2
            color: Theme.raised

            Glyph {
                anchors.centerIn: parent
                name: provider.levels.glyph
                size: Theme.px(14)
                weight: 2.2
            }
        }
    }
    // As wide as "100%", so the pill keeps still while it changes.
    trailingWidth: Theme.px(116) + Theme.pillGap + Math.ceil(textMetrics.advanceWidth) + 1
    trailingComponent: Component {
        Item {
            ProgressBar {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(116)
                height: Theme.px(5)
                value: provider.levels.ratio
                color: provider.accent
            }

            PlasmaLabel {
                anchors.right: parent.right
                height: parent.height
                text: provider.levels.text
                color: Theme.textMuted
                font.pixelSize: Theme.fontBody
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
    expandedSize: Qt.size(Theme.px(300), Theme.px(76))
    expandedComponent: Component {
        NewsExpanded {
            glyph: provider.levels.glyph
            title: provider.title
            subtitle: provider.subtitle
            level: provider.levels.ratio
            accent: provider.accent
        }
    }

    readonly property TextMetrics textMetrics: TextMetrics {
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontBody
        text: provider.levels.muted ? provider.levels.text : "100%"
    }
}
