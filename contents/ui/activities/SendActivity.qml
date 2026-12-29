import QtQuick
import ".."
import "../theme"

// Something is held over the island or was dropped on it: which device shall have it?
ActivityProvider {
    id: provider

    required property var app
    readonly property var outbox: app.outbox
    readonly property int rows: Math.max(1, Math.ceil(outbox.targets.length / columns))
    readonly property int columns: outbox.targets.length > 4 ? Math.ceil(outbox.targets.length / 2) : Math.max(1, outbox.targets.length)
    readonly property int targetHeight: Theme.px(70) + Theme.line(16) + Theme.line(15)

    key: "send"
    active: outbox.phase !== ""
    // Below the news, which says what has become of it.
    priority: 440
    // It is open for as long as somebody needs.
    keepsTime: true
    title: {
        const name = outbox.nameOf(outbox.aimedAt);
        if (outbox.phase === "choosing")
            return i18n("Send to…");

        return name !== "" ? i18n("Send to %1", name) : i18n("Send to…");
    }
    subtitle: outbox.content ? outbox.titleFor(outbox.content) : ""
    visualComponent: Component {
        Item {
            Glyph {
                anchors.centerIn: parent
                name: "send"
                size: Theme.px(17)
                color: Theme.text
            }
        }
    }
    expandedSize: Qt.size(Theme.px(columns > 3 ? 400 : 360), Theme.px(16) + Theme.line(20) + Theme.px(12) + rows * targetHeight + (rows - 1) * Theme.gap + Theme.padding)
    expandedComponent: Component {
        SendExpanded {
            app: provider.app
            columns: provider.columns
            targetHeight: provider.targetHeight
        }
    }
}
