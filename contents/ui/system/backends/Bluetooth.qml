import QtQuick
import org.kde.bluezqt as BluezQt

// From KDE's bluez-qt. It follows the Bluetooth service, so nothing is polled.
QtObject {
    // A switched off radio may take its adapter away with it.
    readonly property bool available: BluezQt.Manager.adapters.length > 0 || BluezQt.Manager.bluetoothBlocked
    readonly property bool powered: BluezQt.Manager.bluetoothOperational
    readonly property string adapterName: BluezQt.Manager.usableAdapter?.name ?? ""
    readonly property var devices: BluezQt.Manager.connectedDevices
    // Whether they are here or not.
    readonly property var paired: BluezQt.Manager.devices.filter((device) => device.paired)

    // Whether somebody wants to see the ones below.
    property bool looking: false
    // Those that are not paired but have a name: { address, name, icon, near }. As a text, because
    // they say many times a second how far away they are, and that is no news.
    readonly property string strangers: JSON.stringify(!looking ? [] : BluezQt.Manager.devices.filter((device) => !device.paired && !device.blocked && device.remoteName !== "").map((device) => ({
        "address": device.address,
        "name": device.name,
        "icon": device.icon,
        // This one says that it hasn't been heard since the search began.
        "near": device.rssi !== -32768
    })))

    function find(address) {
        return BluezQt.Manager.devices.find((device) => device.address === address) ?? null;
    }

    function startSearch() {
        BluezQt.Manager.usableAdapter?.startDiscovery();
    }

    function stopSearch() {
        if (BluezQt.Manager.usableAdapter?.discovering)
            BluezQt.Manager.usableAdapter.stopDiscovery();

    }

    function forget(device) {
        device.adapter.removeDevice(device);
    }

    function setPowered(on) {
        BluezQt.Manager.bluetoothBlocked = !on;
        BluezQt.Manager.adapters.forEach((adapter) => adapter.powered = on);
    }
}
