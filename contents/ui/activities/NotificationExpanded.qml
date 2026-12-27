import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

Item {
    id: notificationPage

    required property var app
    readonly property var notifications: app.notifications
    readonly property int row: notifications.latest

    RowLayout {
        anchors.fill: parent
        spacing: 10

        NotificationVisual {
            Layout.preferredWidth: 58
            Layout.preferredHeight: 58
            Layout.alignment: Qt.AlignVCenter
            source: notificationPage.app.settings.notificationImagesEnabled ? notificationPage.notifications.image(notificationPage.row) : null
            fallbackSource: notificationPage.notifications.icon(notificationPage.row)
            fallbackColor: notificationPage.notifications.accent(notificationPage.row)
            cornerRadius: Theme.radiusPicture
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                spacing: 5

                Kirigami.Icon {
                    Layout.preferredWidth: 14
                    Layout.preferredHeight: 14
                    source: notificationPage.notifications.appIcon(notificationPage.row)
                }

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: notificationPage.notifications.appName(notificationPage.row)
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                Rectangle {
                    Layout.preferredWidth: 6
                    Layout.preferredHeight: 6
                    radius: 3
                    color: notificationPage.notifications.accent(notificationPage.row)
                }
            }

            PlasmaLabel {
                Layout.fillWidth: true
                text: notificationPage.notifications.title(notificationPage.row)
                color: Theme.text
                font.pixelSize: Theme.fontTitle
                font.weight: Font.Bold
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            PlasmaLabel {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: text.length > 0
                text: notificationPage.notifications.body(notificationPage.row)
                textFormat: Text.PlainText
                color: Theme.textSoft
                font.pixelSize: Theme.fontSmall
                wrapMode: Text.Wrap
                elide: Text.ElideRight
                maximumLineCount: notificationPage.app.settings.notificationBodyLines
            }
        }
    }
}
