import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

ActivityProvider {
    id: provider

    required property var app
    readonly property var jobs: app.jobs

    key: "job"
    active: app.settings.jobActivityEnabled && jobs.active
    priority: 300
    lasts: true
    ringFit: 1
    title: jobs.title
    subtitle: jobs.subtitle
    accent: jobs.suspended ? Theme.sand : Theme.sea
    autoCloseMs: app.settings.ongoingPopupMs
    compactText: jobs.fileName || jobs.title
    visualComponent: Component {
        Ring {
            value: Math.max(0, provider.jobs.percentage) / 100
            color: provider.accent

            Glyph {
                anchors.centerIn: parent
                name: provider.jobs.suspended ? "pause" : "download"
                size: Theme.px(13)
                weight: 2.4
                color: provider.accent
            }
        }
    }
    function pause() {
        jobs.toggleSuspended();
    }

    // As wide as "100%", so the pill keeps still while it counts.
    trailingWidth: jobs.percentage >= 0 ? Math.ceil(percentMetrics.advanceWidth) + 1 : 0
    trailingComponent: jobs.percentage >= 0 ? percent : null
    expandedSize: Qt.size(Theme.px(360), Math.max(Theme.px(92), Theme.line(54) + Theme.px(30)))
    expandedComponent: Component {
        JobExpanded {
            jobs: provider.jobs
        }
    }

    readonly property TextMetrics percentMetrics: TextMetrics {
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontBody
        text: "100%"
    }
    readonly property Component percent: Component {
        PlasmaLabel {
            text: provider.jobs.percentage + "%"
            color: Theme.textMuted
            font.pixelSize: Theme.fontBody
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }
    }
}
