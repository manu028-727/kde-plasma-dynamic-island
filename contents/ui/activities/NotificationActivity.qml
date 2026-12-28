import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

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
    accent: notifications.accent(row)
    autoCloseMs: app.settings.notificationPopupMs
    dismissable: notifications.isClosable(row)
    visualComponent: Component {
        NotificationVisual {
            source: provider.icon
        }
    }
    trailingWidth: notifications.count > 1 ? Math.max(18, Math.ceil(countMetrics.advanceWidth) + 11) : 7
    trailingComponent: Component {
        Item {
            Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: provider.notifications.count > 1 ? 18 : width
                radius: height / 2
                color: provider.accent

                PlasmaLabel {
                    anchors.centerIn: parent
                    visible: provider.notifications.count > 1
                    text: provider.notifications.count
                    color: Theme.ink
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.Bold
                }
            }
        }
    }
    // Tall enough for the text, up to the number of lines in the settings.
    expandedSize: Qt.size(360, Math.max(76, 2 * 15 + 37 + (body.text.length > 0 ? 3 + Math.min(body.lineCount, body.maximumLineCount) * body.lineHeight : 0)))
    expandedComponent: Component {
        NotificationExpanded {
            app: provider.app
        }
    }

    // Kept while the last one fades out.
    property var icon: null
    readonly property var currentIcon: active ? notifications.appIcon(row) : null
    onCurrentIconChanged: {
        if (currentIcon)
            icon = currentIcon;

    }

    readonly property TextMetrics countMetrics: TextMetrics {
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontSmall
        font.weight: Font.Bold
        text: provider.notifications.count
    }
    // Only measures the text; NotificationExpanded.qml shows it in the same way.
    readonly property Text body: NotificationBody {
        width: 360 - 2 * Theme.padding - 44 - 12
        text: provider.subtitle
        maximumLineCount: provider.app.settings.notificationBodyLines
    }

    function dismiss() {
        notifications.close(row);
    }
}
