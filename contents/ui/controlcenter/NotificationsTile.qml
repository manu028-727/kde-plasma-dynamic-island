import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."
import "../activities" as Activities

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
        anchors.margins: 10
        spacing: 7

        RowLayout {
            Layout.fillWidth: true
            spacing: 7

            Kirigami.Icon {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                source: notificationsContent.notificationTotal > 0 ? "notifications" : "notifications-disabled"
                color: notificationsContent.notificationTotal > 0 ? "#ff9f0a" : "#8f9099"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: -1

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: i18n("Notifications")
                    color: "#f8f8fb"
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: notificationsContent.notifications.statusText
                    color: "#8f9099"
                    font.pixelSize: 9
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
                    radius: 12
                    color: rowArea.pressed ? "#242630" : rowArea.containsMouse ? "#1a1b24" : "#11121a"
                    border.color: rowArea.activeFocus ? "#8e8eff" : rowArea.containsMouse ? "#343542" : "#242631"
                    border.width: 1
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 7
                    spacing: 8

                    Rectangle {
                        Layout.preferredWidth: notificationsContent.detailed ? 34 : 22
                        Layout.preferredHeight: Layout.preferredWidth
                        radius: Math.min(10, width / 2)
                        color: Qt.rgba(1, 1, 1, 0.05)

                        Activities.NotificationVisual {
                            anchors.fill: parent
                            source: notificationsContent.detailed && app.settings.notificationImagesEnabled ? rowArea.notifications.image(rowArea.modelData) : rowArea.notifications.appIcon(rowArea.modelData)
                            fallbackSource: rowArea.notifications.icon(rowArea.modelData)
                            fallbackColor: rowArea.notifications.accent(rowArea.modelData)
                            cornerRadius: Math.min(10, width / 2)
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
                                color: "#f4f4f8"
                                font.pixelSize: notificationsContent.detailed ? 11 : 10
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
                            color: "#9b9ca6"
                            font.pixelSize: 9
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
            color: "#777884"
            font.pixelSize: 10
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        PlasmaLabel {
            visible: notificationsContent.notificationTotal > 0 && notificationsContent.overflowCount > 0
            Layout.fillWidth: true
            text: i18n("+%1 more", notificationsContent.overflowCount)
            color: "#777884"
            font.pixelSize: 9
            horizontalAlignment: Text.AlignRight
        }
    }

    Kirigami.Icon {
        visible: notificationsContent.iconOnly
        anchors.centerIn: parent
        width: Math.max(20, Math.min(34, parent.width - 14, parent.height - 14))
        height: width
        source: notificationsContent.notificationTotal > 0 ? "notifications" : "notifications-disabled"
        color: notificationsContent.notificationTotal > 0 ? "#ff9f0a" : "#8f9099"
    }

    Rectangle {
        visible: notificationsContent.iconOnly && notificationsContent.notificationTotal > 0
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 7
        width: Math.max(16, countLabel.implicitWidth + 8)
        height: 16
        radius: 8
        color: "#ff453a"

        PlasmaLabel {
            id: countLabel

            anchors.centerIn: parent
            text: notificationsContent.notificationTotal
            color: "#ffffff"
            font.pixelSize: 9
            font.weight: Font.Bold
        }
    }
}
