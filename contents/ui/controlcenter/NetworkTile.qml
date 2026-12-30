import QtQuick
import "../theme"

// The connections in use, and the VPNs that are set up: a click connects or disconnects one.
// Everything else is in the system's network settings.
ListTile {
    id: tile

    readonly property var network: app.network
    readonly property var overview: network.overview
    // { glyph, title, detail, chosen } and the VPN, if it is one.
    readonly property var entries: overview.connections.map((connection) => ({
        "glyph": connection.glyph,
        "title": connection.name,
        "detail": [connection.kind, connection.address].filter((text) => text.length > 0).join("  "),
        "detailShort": "",
        "chosen": true,
        "vpn": null
    })).concat(network.vpns.map((vpn) => ({
        "glyph": "shield",
        "title": vpn.name,
        "detail": network.stateOfVpn(vpn),
        "detailShort": network.stateOfVpn(vpn, true),
        "chosen": vpn.active,
        "vpn": vpn
    })))

    glyph: overview.glyph
    // With rows, the connections are in these.
    title: full ? i18n("Network") : overview.summary
    status: full ? overview.summary : overview.signal >= 0 ? overview.title + " " + i18nc("a percentage", "%1%", overview.signal) : overview.title
    active: overview.connected
    count: entries.length
    onSmallClicked: openList()
    repeater: rows
    ids: entries.map((entry) => entry.vpn?.uuid ?? entry.title)
    badge: 0
    rowHeight: Theme.rowHeight
    emptyText: overview.detailLine
    actions: [
        {
            "glyph": network.wifiEnabled ? "wifi" : "wifi-off",
            "text": network.wifiEnabled ? i18n("Switch Wi-Fi off") : i18n("Switch Wi-Fi on"),
            "enabled": !app.layout.editing,
            "run": () => network.toggleWifi()
        },
        {
            "glyph": "settings",
            "text": i18n("Network settings"),
            "enabled": !app.layout.editing,
            "run": () => app.session.openSettings("network")
        }
    ].slice(network.wifiAvailable ? 0 : 1)

    Repeater {
        id: rows

        readonly property var page: tile.pageOf(tile.entries)

        // The rows stay when something about them changes, and with them the keyboard.
        model: tile.motion.places

        ChoiceRow {
            required property int index
            readonly property var entry: rows.page[index] ?? null

            width: parent.width
            height: tile.rowHeight
            enabled: !tile.app.layout.editing
            plain: !entry?.vpn
            chosen: entry?.chosen ?? false
            waiting: (entry?.vpn ?? null) !== null && entry.vpn.uuid === tile.network.busyVpn
            glyph: entry?.glyph ?? ""
            title: entry?.title ?? ""
            detail: entry?.detail ?? ""
            detailShort: entry?.detailShort ?? ""
            onClicked: entry.vpn ? tile.network.toggleVpn(entry.vpn) : tile.app.session.openSettings("network")
        }
    }
}
