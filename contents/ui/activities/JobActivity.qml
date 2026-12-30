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
    accent: jobs.suspended ? Theme.sand : Theme.progress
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
    readonly property int shownRows: Math.min(4, jobs.count)
    readonly property int rowHeight: Math.max(Theme.px(44), Theme.line(31) + Theme.px(10))
    expandedSize: Qt.size(Theme.px(360), jobs.several ? shownRows * rowHeight + Theme.px(20) + (jobs.count > shownRows ? Theme.px(18) : 0) : Math.max(Theme.px(92), Theme.line(54) + Theme.px(30)))
    expandedComponent: Component {
        JobsExpanded {
            jobs: provider.jobs
            shownRows: provider.shownRows
            rowHeight: provider.rowHeight
        }
    }

    readonly property TextMetrics percentMetrics: TextMetrics {
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontBody
        text: "100%"
    }
    readonly property Component percent: Component {
        PlasmaLabel {
            text: i18nc("a percentage", "%1%", provider.jobs.percentage)
            color: Theme.textMuted
            font.pixelSize: Theme.fontBody
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }
    }
}
