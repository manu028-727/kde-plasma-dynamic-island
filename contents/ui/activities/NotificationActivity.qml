import QtQuick

ActivityProvider {
    id: provider

    required property var app
    readonly property var notifications: app.notifications
    readonly property int row: notifications.latest

    key: "notice"
    active: app.settings.notificationActivityEnabled && notifications.count > 0
    priority: notifications.isCritical(row) ? 400 : 200
    title: notifications.title(row)
    subtitle: notifications.body(row)
    autoCloseMs: app.settings.notificationPopupMs
    visualComponent: Component {
        NotificationVisual {
            source: provider.notifications.appIcon(provider.row)
            fallbackColor: provider.notifications.accent(provider.row)
        }
    }
    compactComponent: Component {
        NotificationCompact {
            notifications: provider.notifications
        }
    }
    expandedComponent: Component {
        NotificationExpanded {
            app: provider.app
        }
    }
}
