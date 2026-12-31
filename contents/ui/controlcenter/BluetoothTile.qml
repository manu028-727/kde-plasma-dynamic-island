import QtQuick
import ".."
import "../theme"

// The Bluetooth devices: the paired ones, and after a search those nearby. A click connects or
// disconnects one, or pairs a new one. A click on the symbol switches Bluetooth on and off.
ListTile {
    id: tile

    readonly property var bluetooth: app.bluetooth
    readonly property var devices: bluetooth.powered ? bluetooth.paired.concat(bluetooth.found) : []
    // Nobody searches for longer than there is a list to see.
    readonly property bool watching: full && visible
    property bool counted: false

    function countIn(now) {
        if (now === counted)
            return ;

        counted = now;
        bluetooth.pairing.watchers += now ? 1 : -1;
    }

    onWatchingChanged: countIn(watching)
    Component.onCompleted: countIn(watching)
    Component.onDestruction: countIn(false)

    function use(device) {
        if (device.paired === false)
            bluetooth.pairing.pair(device.address);
        else
            bluetooth.pairing.toggleDevice(device.address);
    }

    // For a right click on a device.
    function menuOf(device) {
        if (!device)
            return [];

        const isNew = device.paired === false;
        return [{
            "text": isNew ? device.address === bluetooth.pairing.pairingAddress ? i18n("Cancel") : i18nc("a Bluetooth device", "Pair") : device.connected ? i18n("Disconnect") : i18n("Connect"),
            "icon": device.connected ? "network-disconnect" : "network-connect",
            "run": () => tile.use(device)
        }].concat(isNew ? [] : [{
            "text": i18n("Forget this device"),
            "icon": "edit-delete",
            "run": () => bluetooth.pairing.forget(device.address)
        }]);
    }

    readonly property var radioSwitch: ({
        "glyph": "bluetooth",
        "text": bluetooth.powered ? i18n("Switch Bluetooth off") : i18n("Switch Bluetooth on"),
        "run": () => bluetooth.togglePower()
    })
    readonly property var searchButton: ({
        "glyph": bluetooth.pairing.searching ? "close" : "search",
        "text": bluetooth.pairing.searching ? i18n("Stop searching") : i18n("Search for new devices"),
        "enabled": bluetooth.powered,
        "run": () => {
            if (bluetooth.pairing.searching) {
                bluetooth.pairing.endSearch();
                return ;
            }
            if (!full)
                openList();

            bluetooth.pairing.search();
        }
    })
    readonly property var settingsButton: ({
        "glyph": "settings",
        "text": i18n("Bluetooth settings"),
        "run": () => app.session.openSettings("bluetooth")
    })

    glyph: "bluetooth"
    title: i18n("Bluetooth")
    status: full && bluetooth.pairing.searching ? i18n("Searching…") : bluetooth.summary
    active: bluetooth.powered && bluetooth.available
    symbolAction: bluetooth.available ? radioSwitch : null
    count: devices.length
    onSmallClicked: openList()
    repeater: rows
    ids: devices.map((device) => device.address)
    badge: bluetooth.devices.length
    rowHeight: Theme.rowHeight
    emptyText: !bluetooth.available ? i18n("No adapter") : !bluetooth.powered ? i18n("Bluetooth is off") : bluetooth.pairing.searching ? i18n("Searching…") : i18n("No paired devices")
    actions: [searchButton, settingsButton]
    menuActions: bluetooth.available ? [radioSwitch, searchButton, settingsButton] : [settingsButton]

    Repeater {
        id: rows

        readonly property var page: tile.pageOf(tile.devices)

        // The rows stay when a device comes or goes, and with them the keyboard.
        model: tile.motion.places

        ChoiceRow {
            required property int index
            readonly property var device: rows.page[index] ?? null

            width: parent.width
            height: tile.rowHeight
            chosen: device?.connected ?? false
            waiting: device !== null && device.address === tile.bluetooth.pairing.busyAddress
            glyph: device?.glyph ?? "bluetooth"
            level: (device?.battery ?? -1) >= 0 ? device.battery / 100 : -1
            title: device?.name ?? ""
            detail: device ? tile.bluetooth.pairing.stateOf(device) : ""
            hasMenu: true
            onClicked: (mouse) => {
                if (mouse?.button === Qt.RightButton)
                    menu.open(tile.menuOf(device));
                else
                    tile.use(device);
            }
            Keys.onMenuPressed: menu.open(tile.menuOf(device))
        }
    }

    RowMenu {
        id: menu

        app: tile.app
    }
}
