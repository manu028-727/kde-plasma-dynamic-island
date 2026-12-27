import QtQuick
import ".."

ActivityProvider {
    id: provider

    required property var app
    readonly property var jobs: app.jobs

    key: "job"
    active: app.settings.jobActivityEnabled && jobs.active
    priority: 300
    title: jobs.title
    subtitle: jobs.subtitle
    autoCloseMs: app.settings.ongoingPopupMs
    visualComponent: Component {
        Artwork {
            mode: "job"
            progress: Math.max(0, provider.jobs.percentage) / 100
            playing: !provider.jobs.suspended
        }
    }
    compactComponent: Component {
        JobCompact {
            jobs: provider.jobs
        }
    }
    expandedComponent: Component {
        JobExpanded {
            jobs: provider.jobs
        }
    }
}
