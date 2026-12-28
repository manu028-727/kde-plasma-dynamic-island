import QtQuick

// The Bluetooth adapter and what is connected to it.
Item {
    id: bluetooth

    readonly property bool available: backend.item?.available ?? false
    readonly property bool powered: backend.item?.powered ?? false
    // The connected ones: { name, address, battery }, where battery is -1 if unknown.
    readonly property var devices: Array.from(backend.item?.devices ?? []).map((device) => ({
        "name": device.name,
        "address": device.address,
        "battery": device.battery?.percentage ?? -1
    }))
    readonly property var names: devices.map((device) => device.name)

    readonly property string summary: {
        if (!available)
            return i18n("No adapter");
        if (!powered)
            return i18n("Off");
        if (devices.length === 0)
            return i18n("On");
        return devices.length === 1 ? names[0] : i18np("%1 device", "%1 devices", devices.length);
    }
    readonly property string detail: {
        if (!available)
            return i18n("Bluetooth adapter unavailable");
        if (!powered)
            return i18n("Radio disabled");
        if (devices.length === 1)
            return devices[0].battery >= 0 ? i18n("Battery %1%", devices[0].battery) : i18n("Connected");
        if (devices.length > 0)
            return devices.map((device) => device.battery >= 0 ? device.name + " " + device.battery + "%" : device.name).join("\n");
        return backend.item.adapterName || i18n("No connected devices");
    }

    signal connected(string name, string address)

    function togglePower() {
        backend.item?.setPowered(!powered);
    }

    // What was already connected when the island was loaded is no news.
    property var known: null

    onDevicesChanged: Qt.callLater(compare)

    function compare() {
        const now = devices.map((device) => device.address);
        if (known !== null)
            devices.filter((device) => !known.includes(device.address)).forEach((device) => connected(device.name, device.address));

        if (known !== null || settled)
            known = now;

    }

    property bool settled: false

    Timer {
        interval: 3000
        running: true
        onTriggered: {
            bluetooth.settled = true;
            bluetooth.compare();
        }
    }

    Optional {
        id: backend

        backend: "Bluetooth"
    }
}
