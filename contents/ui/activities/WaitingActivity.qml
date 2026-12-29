import QtQuick
import ".."
import "../theme"

// Files, links and texts for devices that aren't there yet. The ring empties as their time runs
// out.
ActivityProvider {
    id: provider

    required property var app
    readonly property var outbox: app.outbox
    readonly property var first: outbox.waiting[0] ?? null
    readonly property int count: outbox.waiting.length
    readonly property int rowHeight: Math.max(Theme.px(48), Theme.line(35) + Theme.px(10))

    key: "outbox"
    active: count > 0
    priority: 280
    lasts: true
    ringFit: 1
    title: count > 1 ? i18np("Waiting for %1 device", "Waiting for %1 devices", count) : i18n("Waiting for %1", first?.name ?? "")
    subtitle: count === 1 && first ? outbox.titleFor(first.content) : ""
    accent: Theme.sand
    autoCloseMs: 6000
    visualComponent: Component {
        Ring {
            value: provider.first ? provider.outbox.timeLeft(provider.first) : 0
            color: provider.accent

            Glyph {
                anchors.centerIn: parent
                name: "send"
                size: Theme.px(13)
                weight: 2.2
                color: provider.accent
            }
        }
    }
    expandedSize: Qt.size(Theme.px(360), Theme.px(20) + Math.min(4, Math.max(1, count)) * rowHeight)
    expandedComponent: Component {
        WaitingExpanded {
            app: provider.app
            rowHeight: provider.rowHeight
        }
    }
}
