import QtQuick
import ".."
import "../activities" as Activities
import "../theme"

// The notifications Plasma has kept.
ListTile {
    id: tile

    required property var app
    readonly property var notifications: app.notifications

    glyph: count > 0 ? "bell" : "bell-off"
    title: i18n("Notifications")
    status: notifications.statusText
    active: count > 0
    accent: Theme.sand
    count: notifications.count
    emptyText: i18n("No notifications")
    rowHeight: Math.max(Theme.px(48), Theme.line(31) + Theme.px(8))
    actions: [
        {
            "glyph": "trash",
            "text": i18n("Clear notifications"),
            "enabled": count > 0,
            "run": () => notifications.clear()
        },
        {
            "glyph": "settings",
            "text": i18n("Notification settings"),
            "run": () => app.session.openSettings("notifications")
        }
    ]
    Accessible.role: Accessible.Grouping
    Accessible.name: title
    Accessible.description: status

    Repeater {
        model: tile.pageOf(tile.notifications.rows(0))

        MouseArea {
            id: row

            required property int modelData
            readonly property var notifications: tile.notifications
            readonly property string body: notifications.body(modelData)

            width: parent.width
            height: tile.rowHeight
            hoverEnabled: true
            enabled: !tile.app.layout.editing
            activeFocusOnTab: enabled
            Accessible.role: Accessible.Button
            Accessible.name: notifications.title(modelData)
            Accessible.description: [notifications.appName(modelData), body].filter((text) => text.length > 0).join(". ")
            Accessible.onPressAction: notifications.open(modelData)
            Keys.onSpacePressed: notifications.open(modelData)
            Keys.onReturnPressed: notifications.open(modelData)
            Keys.onEnterPressed: notifications.open(modelData)
            Keys.onDeletePressed: notifications.close(modelData)
            onClicked: notifications.open(modelData)

            Rectangle {
                anchors.fill: parent
                radius: Theme.radiusRow
                color: Theme.tileHover
            }

            TileHighlight {
                area: row
                radius: Theme.radiusRow
                color: row.pressed ? Theme.raised : Theme.tilePressed
            }

            Activities.NotificationVisual {
                id: visual

                readonly property var picture: tile.app.settings.notificationImagesEnabled ? row.notifications.image(row.modelData) : null

                x: Theme.px(9)
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(30)
                height: Theme.px(30)
                radius: isPicture ? Theme.px(9) : Theme.px(15)
                isPicture: picture !== null
                source: picture ?? row.notifications.appIcon(row.modelData)
            }

            Column {
                anchors.left: visual.right
                anchors.leftMargin: Theme.px(10)
                anchors.right: dismiss.left
                anchors.rightMargin: Theme.px(4)
                anchors.verticalCenter: parent.verticalCenter

                PlasmaLabel {
                    width: parent.width
                    text: row.notifications.title(row.modelData)
                    textFormat: Text.PlainText
                    color: row.notifications.isCritical(row.modelData) ? Theme.coral : Theme.text
                    font.pixelSize: Theme.fontBody
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                PlasmaLabel {
                    width: parent.width
                    text: row.body.length > 0 ? row.body.replace(/\s+/g, " ") : row.notifications.appName(row.modelData)
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }

            IslandButton {
                id: dismiss

                anchors.right: parent.right
                anchors.rightMargin: Theme.px(6)
                anchors.verticalCenter: parent.verticalCenter
                bare: true
                size: Theme.px(28)
                glyph: "close"
                tooltipText: i18n("Dismiss")
                Accessible.description: row.notifications.title(row.modelData)
                enabled: row.enabled && row.notifications.isClosable(row.modelData)
                onClicked: row.notifications.close(row.modelData)
            }
        }
    }
}
