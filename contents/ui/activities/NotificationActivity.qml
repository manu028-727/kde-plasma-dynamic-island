import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

ActivityProvider {
    id: provider

    required property var app
    readonly property var notifications: app.notifications
    readonly property int row: notifications.latest
    // Three fit. Plasma lets an application send more.
    readonly property var buttons: notifications.actions(row).slice(0, 3)
    readonly property bool hasButtons: buttons.length > 0 || notifications.replyOf(row) !== null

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
            source: provider.picture ?? provider.icon
            isPicture: provider.picture !== null
        }
    }
    trailingWidth: notifications.count > 1 ? Math.max(Theme.px(18), Math.ceil(countMetrics.advanceWidth) + Theme.px(11)) : Theme.px(7)
    trailingComponent: Component {
        Item {
            Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: provider.notifications.count > 1 ? Theme.px(18) : width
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
    expandedSize: Qt.size(Theme.px(360), Math.max(Theme.px(76), Theme.px(33) + Theme.line(15) + Theme.line(19) + (body.text.length > 0 ? Theme.px(3) + Math.min(body.lineCount, body.maximumLineCount) * body.lineHeight : 0)) + (hasButtons ? Theme.px(38) : 0))
    expandedComponent: Component {
        NotificationExpanded {
            app: provider.app
        }
    }

    // Kept while the last one fades out.
    property var icon: null
    property var picture: null
    readonly property var currentIcon: active ? notifications.appIcon(row) : null
    // Scripts have no icon, but may have sent a picture. In a property of its own, because a
    // picture gets lost inside of a JavaScript object.
    readonly property var currentPicture: currentIcon === "notifications" && app.settings.notificationImagesEnabled ? notifications.image(row) : null

    function keepLook() {
        if (!active)
            return ;

        icon = currentIcon;
        picture = currentPicture;
    }

    onCurrentIconChanged: keepLook()
    onCurrentPictureChanged: keepLook()

    readonly property TextMetrics countMetrics: TextMetrics {
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontSmall
        font.weight: Font.Bold
        text: provider.notifications.count
    }
    // Only measures the text; NotificationExpanded.qml shows it in the same way.
    readonly property Text body: NotificationBody {
        width: Theme.px(360) - 2 * Theme.padding - Theme.px(44) - Theme.px(12)
        text: provider.subtitle
        maximumLineCount: provider.app.settings.notificationBodyLines
    }

    function dismiss() {
        notifications.close(row);
    }
}
