import QtQuick
import ".."
import "../theme"

Item {
    id: page

    required property var app
    readonly property var notifications: app.notifications
    readonly property int row: notifications.latest

    NotificationVisual {
        id: visual

        anchors.left: parent.left
        anchors.leftMargin: Theme.padding
        anchors.verticalCenter: parent.verticalCenter
        width: 44
        height: 44
        radius: Theme.radiusPicture
        source: page.app.settings.notificationImagesEnabled ? page.notifications.image(page.row) ?? page.notifications.icon(page.row) : page.notifications.icon(page.row)
        isPicture: page.app.settings.notificationImagesEnabled && page.notifications.image(page.row) !== null
    }

    Column {
        anchors.left: visual.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: Theme.padding
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3

        Item {
            width: parent.width
            height: 15

            PlasmaLabel {
                anchors.left: parent.left
                anchors.right: urgent.left
                height: parent.height
                text: page.notifications.appName(page.row)
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
                id: urgent

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: 7
                height: 7
                radius: 3.5
                color: page.notifications.accent(page.row)
            }
        }

        PlasmaLabel {
            width: parent.width
            height: 19
            text: page.notifications.title(page.row)
            color: Theme.text
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
            verticalAlignment: Text.AlignVCenter
        }

        NotificationBody {
            width: parent.width
            visible: text.length > 0
            text: page.notifications.body(page.row)
            maximumLineCount: page.app.settings.notificationBodyLines
        }
    }
}
