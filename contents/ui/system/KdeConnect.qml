import QtQuick
import "KdeConnectCli.js" as KdeConnectCli

// Phones and other devices paired through KDE Connect.
Item {
    id: kdeConnect

    required property Commands commands

    property var devices: []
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

    function refresh() {
        // It answers in the user's language otherwise.
        commands.run("env LANGUAGE=en LC_ALL=C.UTF-8 kdeconnect-cli --list-devices", (text) => {
            const found = KdeConnectCli.parseDevices(text);
            // The rows on screen are only rebuilt if something has changed.
            if (JSON.stringify(found) !== JSON.stringify(devices))
                devices = found;

        });
    }

    function stateOf(device) {
        if (!device.paired)
            return i18nc("a phone", "not paired");

        return device.reachable ? i18nc("a phone", "paired, reachable") : i18nc("a phone", "paired");
    }

    // Also looks for devices that have just joined the network.
    function search() {
        commands.run("kdeconnect-cli --refresh");
        refresh();
    }

    // action: "ping", "ring" or "mount"
    function send(id, action) {
        if (id.length > 0)
            commands.run("kdeconnect-cli --device " + KdeConnectCli.shellQuote(id) + " --" + action);
    }
}
