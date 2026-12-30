import QtQuick
import ".."
import "../theme"

// The paired Bluetooth devices. A click connects or disconnects one.
ListTile {
    id: tile

    readonly property var bluetooth: app.bluetooth

    glyph: "bluetooth"
    title: i18n("Bluetooth")
    status: bluetooth.summary
    active: bluetooth.powered && bluetooth.available
    count: bluetooth.powered ? bluetooth.paired.length : 0
    onSmallClicked: openList()
    repeater: rows
    ids: bluetooth.powered ? bluetooth.paired.map((device) => device.address) : []
    badge: bluetooth.devices.length
    rowHeight: Theme.rowHeight
    emptyText: !bluetooth.available ? i18n("No adapter") : !bluetooth.powered ? i18n("Bluetooth is off") : i18n("No paired devices")
    actions: [
        {
            "glyph": "power",
            "text": bluetooth.powered ? i18n("Switch off") : i18n("Switch on"),
            "enabled": !app.layout.editing && bluetooth.available,
            "run": () => bluetooth.togglePower()
        },
        {
            "glyph": "settings",
            "text": i18n("Bluetooth settings"),
            "enabled": !app.layout.editing,
            "run": () => app.session.openSettings("bluetooth")
        }
    ]

    Repeater {
        id: rows

        readonly property var page: tile.bluetooth.powered ? tile.pageOf(tile.bluetooth.paired) : []

        // The rows stay when a device comes or goes, and with them the keyboard.
        model: tile.motion.places

        ChoiceRow {
            required property int index
            readonly property var device: rows.page[index] ?? null

            width: parent.width
            height: tile.rowHeight
            enabled: !tile.app.layout.editing
            chosen: device?.connected ?? false
            waiting: device !== null && device.address === tile.bluetooth.busyAddress
            glyph: device?.glyph ?? "bluetooth"
            level: (device?.battery ?? -1) >= 0 ? device.battery / 100 : -1
            title: device?.name ?? ""
            detail: device ? tile.bluetooth.stateOf(device) : ""
            onClicked: tile.bluetooth.toggleDevice(device.address)
        }
    }
}
