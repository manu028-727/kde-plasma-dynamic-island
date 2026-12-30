import QtQuick
import ".."
import "../system"
import "../system/DeviceKind.js" as DeviceKind
import "../theme"

// Phones, tablets and other computers, with their battery. A click opens one with everything
// that can be done with it.
ListTile {
    id: tile

    readonly property var kdeConnect: app.kdeConnect

    glyph: "phone"
    title: i18n("KDE Connect")
    titleShort: i18nc("short for KDE Connect", "Devices")
    status: kdeConnect.summary
    statusShort: kdeConnect.summaryShort
    active: kdeConnect.reachableCount > 0
    count: kdeConnect.devices.length
    repeater: rows
    ids: kdeConnect.devices.map((device) => device.deviceId)
    emptyText: i18n("No devices found")
    rowHeight: Theme.deviceRowHeight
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

    // With only one there is nothing to choose.
    onSmallClicked: count === 1 ? app.showDevice(kdeConnect.devices[0].deviceId) : openList()

    Repeater {
        id: rows

        readonly property var page: tile.pageOf(tile.kdeConnect.devices)

        // The rows stay while a device comes or goes.
        model: tile.motion.places

        MouseArea {
            id: row

            required property int index
            readonly property var device: rows.page[index] ?? null
            readonly property bool there: device?.reachable ?? false
            readonly property int charge: device ? tile.kdeConnect.chargeOf(device) : -1
            readonly property string stateText: device ? tile.kdeConnect.stateOf(device) : ""
            readonly property string playing: there && media.active && media.playing ? i18nc("music or a video, on a phone", "Playing: %1", media.title) : ""

            Media {
                id: media

                remote: true
                device: row.device?.name ?? ""
                deviceNames: tile.kdeConnect.names
                watched: false
            }

            function open() {
                tile.app.showDevice(device.deviceId);
            }

            width: parent.width
            height: tile.rowHeight
            hoverEnabled: true
            enabled: !tile.app.layout.editing
            activeFocusOnTab: enabled
            Accessible.role: Accessible.Button
            Accessible.name: device?.name ?? ""
            Accessible.description: [stateText, playing].filter((text) => text.length > 0).join(". ")
            Accessible.onPressAction: open()
            Keys.onSpacePressed: open()
            Keys.onReturnPressed: open()
            Keys.onEnterPressed: open()
            onClicked: open()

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

            // How full its battery is, or was.
            Ring {
                id: ring

                x: Theme.px(8)
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(30)
                height: width
                thickness: Theme.px(2.5)
                value: Math.max(0, row.charge) / 100
                color: !row.there ? Theme.textFaint : row.charge <= 15 && !row.device.charging ? Theme.coral : row.device.charging ? Theme.mint : Theme.progress

                Glyph {
                    anchors.centerIn: parent
                    name: DeviceKind.glyph(row.device?.type ?? "")
                    size: Theme.px(15)
                    color: row.there ? Theme.text : Theme.textMuted
                }
            }

            Column {
                anchors.left: ring.right
                anchors.leftMargin: Theme.px(10)
                anchors.right: buttons.visible ? buttons.left : parent.right
                anchors.rightMargin: Theme.px(6)
                anchors.verticalCenter: parent.verticalCenter

                PlasmaLabel {
                    width: parent.width
                    text: row.device?.name ?? ""
                    textFormat: Text.PlainText
                    color: row.there ? Theme.text : Theme.textSoft
                    font.pixelSize: Theme.fontBody
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                PlasmaLabel {
                    width: parent.width
                    // The ring goes on showing the battery.
                    text: row.playing || row.stateText
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }

            // The quickest way to what is wanted most.
            Row {
                id: buttons

                anchors.right: parent.right
                anchors.rightMargin: Theme.px(6)
                anchors.verticalCenter: parent.verticalCenter
                visible: row.there && tile.width >= Theme.px(220)
                spacing: Theme.px(2)

                // What plays there.
                IslandButton {
                    visible: media.active && media.canPlayPause
                    bare: true
                    size: Theme.px(30)
                    glyph: media.playing ? "pause" : "play"
                    tooltipText: media.playing ? i18n("Pause") : i18n("Play")
                    enabled: row.enabled
                    Accessible.description: row.device?.name ?? ""
                    onClicked: media.playPause()
                }

                IslandButton {
                    visible: (row.device?.canSend ?? false) && tile.kdeConnect.canChoose
                    bare: true
                    size: Theme.px(30)
                    glyph: "file"
                    tooltipText: i18n("Send files")
                    enabled: row.enabled
                    Accessible.description: row.device?.name ?? ""
                    onClicked: tile.kdeConnect.chooseFiles(row.device.deviceId)
                }

                IslandButton {
                    visible: row.device?.canRing ?? false
                    bare: true
                    size: Theme.px(30)
                    glyph: "bell"
                    tooltipText: i18n("Ring device")
                    enabled: row.enabled
                    Accessible.description: row.device?.name ?? ""
                    onClicked: row.device.ring()
                }

                IslandButton {
                    visible: row.device?.hasFiles ?? false
                    bare: true
                    size: Theme.px(30)
                    glyph: "folder"
                    tooltipText: i18n("Open its files")
                    enabled: row.enabled
                    Accessible.description: row.device?.name ?? ""
                    onClicked: row.device.openFiles()
                }
            }
        }
    }
}
