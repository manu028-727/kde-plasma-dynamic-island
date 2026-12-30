import QtQuick
import "DeviceState.js" as DeviceState
import "KdeConnectCli.js" as KdeConnectCli

// Phones, tablets and other computers paired through KDE Connect.
Item {
    id: kdeConnect

    required property Commands commands
    // What was known about each device when it was last there, as it was saved.
    property string savedText: ""

    signal saveRequested(string text)
    // Files were handed over to KDE Connect, or couldn't be.
    signal sent(string name, int count)
    signal notSent(string name)

    // See backends/DeviceLink.qml for what each of them has. Those that are there come first.
    readonly property var devices: DeviceState.sorted(backend.item ? backend.item.devices : fallback)
    // Whether it notices by itself when a device comes.
    readonly property bool watches: backend.item !== null
    readonly property var names: devices.map((device) => device.name)
    readonly property int reachableCount: devices.filter((device) => device.reachable).length
    readonly property string summary: {
        if (devices.length === 0)
            return i18n("No devices");
        if (devices.length === 1)
            return devices[0].name;
        if (reachableCount > 0)
            return i18np("%1 reachable device", "%1 reachable devices", reachableCount);
        return i18np("%1 paired device", "%1 paired devices", devices.length);
    }
    // For where there is no room for that.
    readonly property string summaryShort: devices.length < 2 ? "" : reachableCount > 0 ? i18np("%1 device", "%1 devices", reachableCount) : i18nc("a phone", "Not in reach")

    function deviceById(id) {
        return id === "" ? null : devices.find((device) => device.deviceId === id) ?? null;
    }

    // ---- The battery, also of a device that isn't there ----

    property var known: DeviceState.parse(savedText)

    // Its charge now, or when it was last there. -1 if nobody knows.
    function chargeOf(device) {
        return device.reachable && device.charge >= 0 ? device.charge : known[device.deviceId]?.charge ?? -1;
    }

    function stateOf(device) {
        if (!device.paired)
            return i18nc("a phone", "Not paired");

        if (device.reachable && device.charge >= 0)
            return device.charging ? i18n("%1%, charging", device.charge) : i18nc("a percentage", "%1%", device.charge);

        if (device.reachable)
            return i18nc("a phone", "Connected");

        const last = known[device.deviceId];
        if (!last)
            return i18nc("a phone", "Not in reach");

        const when = new Date(last.at);
        const isToday = when.toDateString() === new Date().toDateString();
        return isToday ? i18nc("battery, time", "%1% at %2", last.charge, Qt.locale().toString(when, Qt.locale().timeFormat(Locale.ShortFormat))) : i18nc("battery, date", "%1% on %2", last.charge, Qt.locale().toString(when, Qt.locale().dateFormat(Locale.ShortFormat)));
    }

    function remember(device) {
        // It is on its way out: the time is new, the charge is the last one.
        const charge = device.charge >= 0 ? device.charge : known[device.deviceId]?.charge ?? -1;
        if (charge < 0 || !device.paired)
            return ;

        known = DeviceState.remember(known, device.deviceId, charge, Date.now());
        saveRequested(JSON.stringify(known));
    }

    Instantiator {
        // Not the sorted list, which is a new one each time that a device comes or goes.
        model: backend.item ? backend.item.devices : kdeConnect.fallback

        delegate: QtObject {
            id: watch

            required property var modelData
            readonly property int charge: modelData?.charge ?? -1
            readonly property bool reachable: modelData?.reachable ?? false
            property bool wasReachable: false

            onChargeChanged: {
                if (charge >= 0)
                    kdeConnect.remember(modelData);

            }
            onReachableChanged: {
                if (wasReachable && !reachable)
                    kdeConnect.remember(modelData);

                wasReachable = reachable;
            }
        }
    }

    // ---- Sending ----

    property string sendingTo: ""
    property string sendingName: ""
    property QtObject chooser: null

    // Asks for files and sends them to this device.
    function chooseFiles(id) {
        sendingTo = id;
        sendingName = deviceById(id)?.name ?? "";
        if (!chooser)
            chooser = chooserComponent.createObject(kdeConnect);

        chooser.item?.open(i18n("Send to %1", sendingName));
    }

    readonly property bool canChoose: chooser === null || !chooser.ready || chooser.item !== null

    Component {
        id: chooserComponent

        Optional {
            backend: "FileChooser"
        }
    }

    Connections {
        function onChosen(urls) {
            // It may have gone away while the files were being chosen.
            const device = kdeConnect.deviceById(kdeConnect.sendingTo);
            if (!device?.reachable || !device.canSend) {
                kdeConnect.notSent(device?.name || kdeConnect.sendingName);
                return ;
            }
            device.sendFiles(urls);
            kdeConnect.sent(device.name, urls.length);
        }

        target: kdeConnect.chooser?.item ?? null
    }

    // ---- Where the devices come from ----

    Optional {
        id: backend

        backend: "KdeConnect"
    }

    // Without KDE Connect's module: from its command, while the control center is open.
    property var fallback: []

    function refresh() {
        backend.item?.renew();
        if (!backend.ready || backend.item)
            return ;

        // It answers in the user's language otherwise.
        commands.run("env LANGUAGE=en LC_ALL=C.UTF-8 kdeconnect-cli --list-devices", (text) => {
            const found = KdeConnectCli.parseDevices(text);
            const before = fallback;
            fallback = found.map((one) => {
                const device = before.find((old) => old.deviceId === one.id) ?? cliDevice.createObject(kdeConnect, { "runner": commands, "deviceId": one.id });
                Object.assign(device, { "name": one.name, "reachable": one.reachable, "paired": one.paired });
                return device;
            });
            before.filter((device) => !fallback.includes(device)).forEach((device) => device.destroy());
        });
    }

    Component {
        id: cliDevice

        CliDevice {
        }
    }

    // Also looks for devices that have just joined the network.
    function search() {
        commands.run("kdeconnect-cli --refresh");
        refresh();
    }
}
