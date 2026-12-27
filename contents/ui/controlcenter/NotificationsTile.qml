import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."
import "../activities" as Activities
import "../theme"

Item {
    id: notificationsContent

    required property var app
    readonly property var notifications: app.notifications
    readonly property int notificationTotal: notifications.count
    readonly property bool iconOnly: width < 100 || height < 62
    readonly property bool compact: width < 170 || height < 118
    readonly property bool detailed: width >= 230 && height >= 150
    readonly property int rowHeight: detailed ? 52 : 30
    readonly property int rowLimit: compact ? 1 : Math.max(1, Math.floor((height - 56) / rowHeight))
    readonly property int overflowCount: Math.max(0, notificationTotal - rowLimit)

    activeFocusOnTab: false
    Accessible.role: Accessible.Grouping
    Accessible.name: i18n("Notifications")

    ColumnLayout {
        visible: !notificationsContent.iconOnly
        anchors.fill: parent
        anchors.margins: Theme.paddingTile
        spacing: 7

        RowLayout {
            Layout.fillWidth: true
            spacing: 7

            Kirigami.Icon {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                source: notificationsContent.notificationTotal > 0 ? "notifications" : "notifications-disabled"
                color: notificationsContent.notificationTotal > 0 ? Theme.orange : Theme.textMuted
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: -1

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: i18n("Notifications")
                    color: Theme.text
                    font.pixelSize: Theme.fontTitle
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: notificationsContent.notifications.statusText
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }

            IslandButton {
                visible: !notificationsContent.compact
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                iconName: "edit-clear-all"
                tooltipText: i18n("Clear notifications")
                compact: true
                enabled: notificationsContent.notificationTotal > 0
                onClicked: notificationsContent.notifications.clear()
            }

            IslandButton {
                visible: !notificationsContent.compact
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                iconName: "settings"
                tooltipText: i18n("Notification settings")
                compact: true
                onClicked: app.session.openSettings("notifications")
            }
        }

        Repeater {
            model: notificationsContent.notifications.rows(notificationsContent.rowLimit)

            delegate: MouseArea {
                id: rowArea

                required property int modelData
                readonly property var notifications: notificationsContent.notifications

                Layout.fillWidth: true
                Layout.preferredHeight: notificationsContent.rowHeight
                hoverEnabled: true
                enabled: !app.layout.editing
                activeFocusOnTab: enabled
                Accessible.role: Accessible.Button
                Accessible.name: rowArea.notifications.title(rowArea.modelData)
                Accessible.description: rowArea.notifications.appName(rowArea.modelData)
                Accessible.onPressAction: rowArea.notifications.open(rowArea.modelData)
                Keys.onSpacePressed: rowArea.notifications.open(rowArea.modelData)
                Keys.onReturnPressed: rowArea.notifications.open(rowArea.modelData)
                Keys.onEnterPressed: rowArea.notifications.open(rowArea.modelData)
                onPressed: rowArea.forceActiveFocus()
                onClicked: rowArea.notifications.open(rowArea.modelData)

                Rectangle {
                    anchors.fill: parent
                    radius: Theme.radiusRow
                    color: rowArea.pressed ? Theme.tilePressed : rowArea.containsMouse ? Theme.tileHover : Theme.card
                    border.color: rowArea.activeFocus ? Theme.focus : rowArea.containsMouse ? Theme.edge : Theme.edge
                    border.width: 1
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 7
                    spacing: 8

                    Rectangle {
                        Layout.preferredWidth: notificationsContent.detailed ? 34 : 22
                        Layout.preferredHeight: Layout.preferredWidth
                        radius: Math.min(Theme.radiusRow, width / 2)
                        color: Qt.alpha(Theme.text, 0.05)

                        Activities.NotificationVisual {
                            anchors.fill: parent
                            source: notificationsContent.detailed && app.settings.notificationImagesEnabled ? rowArea.notifications.image(rowArea.modelData) : rowArea.notifications.appIcon(rowArea.modelData)
                            fallbackSource: rowArea.notifications.icon(rowArea.modelData)
                            fallbackColor: rowArea.notifications.accent(rowArea.modelData)
                            cornerRadius: Math.min(Theme.radiusRow, width / 2)
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: notificationsContent.detailed ? 2 : -1

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 5

                            PlasmaLabel {
                                Layout.fillWidth: true
                                text: rowArea.notifications.title(rowArea.modelData)
                                color: Theme.text
                                font.pixelSize: notificationsContent.detailed ? Theme.fontLabel : Theme.fontBody
                                font.weight: Font.Bold
                                elide: Text.ElideRight
                                maximumLineCount: 1
                            }

                            Rectangle {
                                visible: notificationsContent.detailed
                                Layout.preferredWidth: 6
                                Layout.preferredHeight: 6
                                radius: 3
                                color: rowArea.notifications.accent(rowArea.modelData)
                            }
                        }

                        PlasmaLabel {
                            Layout.fillWidth: true
                            text: notificationsContent.detailed && rowArea.notifications.body(rowArea.modelData).length > 0 ? rowArea.notifications.body(rowArea.modelData) : rowArea.notifications.appName(rowArea.modelData)
                            textFormat: Text.PlainText
                            color: Theme.textMuted
                            font.pixelSize: Theme.fontSmall
                            wrapMode: Text.Wrap
                            elide: Text.ElideRight
                            maximumLineCount: notificationsContent.detailed ? Math.min(2, app.settings.notificationBodyLines) : 1
                        }
                    }

                    IslandButton {
                        visible: !notificationsContent.compact
                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 24
                        iconName: "window-close"
                        tooltipText: i18n("Dismiss")
                        compact: true
                        enabled: rowArea.notifications.isClosable(rowArea.modelData)
                        onClicked: rowArea.notifications.close(rowArea.modelData)
                    }
                }
            }
        }

        PlasmaLabel {
            visible: notificationsContent.notificationTotal <= 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            text: i18n("Quiet")
            color: Theme.textFaint
            font.pixelSize: Theme.fontBody
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        PlasmaLabel {
            visible: notificationsContent.notificationTotal > 0 && notificationsContent.overflowCount > 0
            Layout.fillWidth: true
            text: i18n("+%1 more", notificationsContent.overflowCount)
            color: Theme.textFaint
            font.pixelSize: Theme.fontSmall
            horizontalAlignment: Text.AlignRight
        }
    }

    Kirigami.Icon {
        visible: notificationsContent.iconOnly
        anchors.centerIn: parent
        width: Math.max(20, Math.min(34, parent.width - 14, parent.height - 14))
        height: width
        source: notificationsContent.notificationTotal > 0 ? "notifications" : "notifications-disabled"
        color: notificationsContent.notificationTotal > 0 ? Theme.orange : Theme.textMuted
    }

    Rectangle {
        visible: notificationsContent.iconOnly && notificationsContent.notificationTotal > 0
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 7
        width: Math.max(16, countLabel.implicitWidth + 8)
        height: 16
        radius: 8
        color: Theme.red

        PlasmaLabel {
            id: countLabel

            anchors.centerIn: parent
            text: notificationsContent.notificationTotal
            color: Theme.text
            font.pixelSize: Theme.fontSmall
            font.weight: Font.Bold
        }
    }
}
