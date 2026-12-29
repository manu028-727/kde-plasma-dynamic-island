import QtQuick
import ".."
import "../theme"

// The paired Bluetooth devices. A click connects or disconnects one.
ListTile {
    id: tile

    required property var app
    readonly property var bluetooth: app.bluetooth

    glyph: "bluetooth"
    title: i18n("Bluetooth")
    status: bluetooth.summary
    active: bluetooth.powered && bluetooth.available
    count: bluetooth.powered ? bluetooth.paired.length : 0
    badge: bluetooth.devices.length
    rowHeight: Theme.px(35)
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
    onSymbolClicked: app.session.openSettings("bluetooth")
    Accessible.role: Accessible.Grouping
    Accessible.name: title
    Accessible.description: status

    Repeater {
        model: tile.pageOf(tile.bluetooth.paired)

        ChoiceRow {
            required property var modelData

            width: parent.width
            height: tile.rowHeight
            enabled: !tile.app.layout.editing
            chosen: modelData.connected
            waiting: modelData.address === tile.bluetooth.busyAddress
            title: modelData.name
            detail: tile.bluetooth.stateOf(modelData)
            onClicked: tile.bluetooth.toggleDevice(modelData.address)
        }
    }
}
