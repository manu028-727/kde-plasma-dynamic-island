import QtQuick
import QtQuick.Layouts
import ".."
import "../theme"

Item {
    id: notificationCompact

    required property var notifications
    readonly property int unreadCount: notifications.unreadCount

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 2
        spacing: 5

        PlasmaLabel {
            Layout.fillWidth: true
            text: notificationCompact.notifications.title(notificationCompact.notifications.latest)
            color: Theme.text
            font.pixelSize: Theme.fontSmall
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        Item {
            Layout.preferredWidth: Math.max(18, unreadLabel.implicitWidth + 10)
            Layout.preferredHeight: 18

            Rectangle {
                id: unreadPulse

                anchors.centerIn: parent
                width: parent.width
                height: parent.height
                radius: height / 2
                color: Theme.orange
                opacity: 0.16

                SequentialAnimation on scale {
                    running: notificationCompact.unreadCount > 0 && Theme.animated
                    loops: Animation.Infinite
                    NumberAnimation { to: 1.12; duration: 520; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 520; easing.type: Easing.InOutSine }
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: Qt.alpha(Theme.orange, 0.16)
                border.color: Qt.alpha(Theme.orange, 0.45)
                border.width: 1
            }

            PlasmaLabel {
                id: unreadLabel

                anchors.centerIn: parent
                text: notificationCompact.unreadCount > 0 ? String(notificationCompact.unreadCount) : "!"
                color: Theme.orange
                font.pixelSize: Theme.fontSmall
                font.weight: Font.Bold
            }
        }
    }
}
