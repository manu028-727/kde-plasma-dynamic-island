import QtQuick
import "../system/NetworkState.js" as NetworkState
import "../theme"

// The connections in use, the Wi-Fi networks nearby, and the VPNs that are set up. A click connects
// or disconnects one. A click on the symbol switches Wi-Fi on and off.
ListTile {
    id: tile

    readonly property var network: app.network
    readonly property var overview: network.overview
    // It searches for as long as there is a list to see.
    readonly property bool watching: full && visible
    property bool counted: false

    function countIn(now) {
        if (now === counted)
            return ;

        counted = now;
        network.watchers += now ? 1 : -1;
    }

    onWatchingChanged: countIn(watching)
    Component.onCompleted: countIn(watching)
    Component.onDestruction: countIn(false)

    // Until the first search is over, the one in use is known from elsewhere.
    readonly property var wired: overview.connections.filter((connection) => connection.type !== "wifi" || network.nearby.length === 0)
    // { key, kind, glyph, title, detail, detailShort, chosen, waiting, mark, one }
    readonly property var entries: wired.map((connection) => ({
        "key": connection.type + ":" + connection.name,
        "kind": "connection",
        "glyph": connection.glyph,
        "title": connection.name,
        "detail": [connection.kind, connection.address].filter((text) => text.length > 0).join("  "),
        "detailShort": connection.kind,
        "chosen": true,
        "waiting": false,
        "mark": "",
        "one": connection
    })).concat(network.nearby.map((one) => ({
        "key": "wifi:" + one.ssid,
        "kind": "wifi",
        "glyph": NetworkState.signalGlyph(one.signal),
        "title": one.ssid,
        "detail": network.wifi.stateOf(one) + (one.state === "connected" && one.ssid !== network.wifi.busy && overview.wifiAddress ? "  " + overview.wifiAddress : ""),
        "detailShort": network.wifi.stateOf(one),
        "chosen": one.state === "connected",
        "waiting": one.ssid === network.wifi.busy || one.state === "connecting",
        "mark": one.security === "none" ? "" : "lock",
        "one": one
    })), network.vpns.map((vpn) => ({
        "key": "vpn:" + vpn.uuid,
        "kind": "vpn",
        "glyph": "shield",
        "title": vpn.name,
        "detail": network.stateOfVpn(vpn),
        "detailShort": network.stateOfVpn(vpn, true),
        "chosen": vpn.active,
        "waiting": vpn.uuid === network.busyVpn,
        "mark": "",
        "one": vpn
    })))

    function use(entry) {
        if (entry.kind === "vpn")
            network.toggleVpn(entry.one);
        else if (entry.kind === "wifi")
            network.wifi.choose(entry.one);
        else
            app.session.openSettings("network");
    }

    // For a right click on a network.
    function menuOf(entry) {
        const one = entry?.one;
        if (entry?.kind !== "wifi")
            return [];

        return [{
            "text": one.state === "connected" ? i18n("Disconnect") : i18n("Connect"),
            "icon": one.state === "connected" ? "network-disconnect" : "network-connect",
            "run": () => network.wifi.choose(one)
        }].concat(one.known ? [{
            "text": i18n("Forget this network"),
            "icon": "edit-delete",
            "run": () => network.wifi.forget(one)
        }] : []);
    }

    readonly property var wifiSwitch: ({
        "glyph": network.wifiEnabled ? "wifi" : "wifi-off",
        "text": network.wifiEnabled ? i18n("Switch Wi-Fi off") : i18n("Switch Wi-Fi on"),
        "run": () => network.toggleWifi()
    })
    readonly property var settingsButton: ({
        "glyph": "settings",
        "text": i18n("Network settings"),
        "run": () => app.session.openSettings("network")
    })
    // The symbol is that of Wi-Fi, and not of a cable. Then it is the switch.
    readonly property bool switches: network.wifiAvailable && overview.glyph.startsWith("wifi")

    glyph: overview.glyph
    // With rows, the connections are in these.
    title: full ? i18n("Network") : overview.summary
    status: full ? network.wifiAvailable && !network.wifiEnabled ? i18n("Wi-Fi is off") : overview.summary : overview.signal >= 0 ? overview.title + " " + i18nc("a percentage", "%1%", overview.signal) : overview.title
    active: overview.connected
    symbolAction: switches ? wifiSwitch : null
    count: entries.length
    onSmallClicked: openList()
    repeater: rows
    ids: entries.map((entry) => entry.key)
    badge: 0
    rowHeight: Theme.rowHeight
    emptyText: network.searching ? i18n("Searching…") : overview.detailLine
    actions: switches || !network.wifiAvailable ? [settingsButton] : [wifiSwitch, settingsButton]
    menuActions: network.wifiAvailable ? [wifiSwitch, settingsButton] : [settingsButton]

    Repeater {
        id: rows

        readonly property var page: tile.pageOf(tile.entries)

        // The rows stay when something about them changes, and with them the keyboard.
        model: tile.motion.places

        Item {
            id: place

            required property int index
            readonly property var entry: rows.page[index] ?? null
            readonly property bool asks: entry?.kind === "wifi" && entry.one.ssid === tile.network.wifi.asking

            width: parent.width
            height: tile.rowHeight

            ChoiceRow {
                id: row

                anchors.fill: parent
                visible: !place.asks
                plain: place.entry?.kind === "connection"
                chosen: place.entry?.chosen ?? false
                waiting: place.entry?.waiting ?? false
                glyph: place.entry?.glyph ?? ""
                title: place.entry?.title ?? ""
                detail: place.entry?.detail ?? ""
                detailShort: place.entry?.detailShort ?? ""
                mark: place.entry?.mark ?? ""
                hasMenu: place.entry?.kind === "wifi"
                onClicked: (mouse) => {
                    if (mouse?.button === Qt.RightButton)
                        menu.open(tile.menuOf(place.entry));
                    else
                        tile.use(place.entry);
                }
                Keys.onMenuPressed: menu.open(tile.menuOf(place.entry))
            }

            Loader {
                anchors.fill: parent
                active: place.asks
                sourceComponent: PasswordRow {
                    id: password

                    title: place.entry?.title ?? ""
                    fits: NetworkState.passwordFits(place.entry?.one.security ?? "", text)
                    Component.onCompleted: {
                        text = tile.network.wifi.typed;
                        tile.app.island.takeKeyboard();
                        takeFocus();
                    }
                    onTextChanged: tile.network.wifi.typed = text
                    onAccepted: tile.network.wifi.connect(place.entry.one, text)
                    onCanceled: {
                        tile.network.wifi.asking = "";
                        row.forceActiveFocus();
                    }
                }
            }
        }
    }

    RowMenu {
        id: menu

        app: tile.app
    }
}
