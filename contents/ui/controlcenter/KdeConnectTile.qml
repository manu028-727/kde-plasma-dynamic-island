import QtQuick
import ".."
import "../system"
import "../theme"

// Phones and what can be done with them.
ListTile {
    id: tile

    required property var app
    readonly property var kdeConnect: app.kdeConnect

    glyph: "phone"
    title: i18n("KDE Connect")
    status: kdeConnect.summary
    active: kdeConnect.reachableCount > 0
    count: kdeConnect.devices.length
    emptyText: i18n("No devices found")
    rowHeight: Math.max(Theme.px(40), Theme.line(31) + Theme.px(6))
    actions: [
        {
            "glyph": "refresh",
            "text": i18n("Refresh devices"),
            "run": () => kdeConnect.search()
        },
        {
            "glyph": "settings",
            "text": i18n("Open KDE Connect"),
            "run": () => app.session.openSettings("kdeconnect")
        }
    ]
    Accessible.role: Accessible.Grouping
    Accessible.name: title
    Accessible.description: status

    Repeater {
        model: tile.kdeConnect.devices.slice(0, tile.capacity)

        Rectangle {
            id: row

            required property var modelData
            readonly property Optional files: Optional {
                id: files

                backend: "DeviceFiles"
                initially: ({
                    "deviceId": row.modelData.id
                })
            }

            width: parent.width
            height: tile.rowHeight
            radius: Theme.radiusRow
            color: Theme.tileHover

            Rectangle {
                id: dot

                x: Theme.px(12)
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(8)
                height: Theme.px(8)
                radius: width / 2
                color: row.modelData.reachable ? Theme.mint : Theme.textFaint
            }

            Column {
                anchors.left: dot.right
                anchors.leftMargin: Theme.px(10)
                anchors.right: buttons.left
                anchors.rightMargin: Theme.px(6)
                anchors.verticalCenter: parent.verticalCenter

                PlasmaLabel {
                    width: parent.width
                    text: row.modelData.name
                    textFormat: Text.PlainText
                    color: Theme.text
                    font.pixelSize: Theme.fontBody
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                PlasmaLabel {
                    width: parent.width
                    text: tile.kdeConnect.stateOf(row.modelData)
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }

            Row {
                id: buttons

                anchors.right: parent.right
                anchors.rightMargin: Theme.px(6)
                anchors.verticalCenter: parent.verticalCenter
                visible: row.modelData.id.length > 0 && row.modelData.reachable && tile.width >= Theme.px(220)
                spacing: Theme.px(2)

                Repeater {
                    model: [
                        {
                            "glyph": "message",
                            "text": i18n("Ping device"),
                            "action": "ping"
                        },
                        {
                            "glyph": "bell",
                            "text": i18n("Ring device"),
                            "action": "ring"
                        },
                        {
                            "glyph": "folder",
                            "text": i18n("Open its files"),
                            "action": "files"
                        }
                    ]

                    IslandButton {
                        required property var modelData

                        visible: modelData.action !== "files" || (files.item?.available ?? false)
                        bare: true
                        size: Theme.px(30)
                        enabled: !tile.app.layout.editing
                        glyph: modelData.glyph
                        tooltipText: modelData.text
                        Accessible.description: row.modelData.name
                        onClicked: modelData.action === "files" ? files.item.open() : tile.kdeConnect.send(row.modelData.id, modelData.action)
                    }
                }
            }
        }
    }
}
