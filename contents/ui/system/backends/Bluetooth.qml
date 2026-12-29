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

    function setPowered(on) {
        BluezQt.Manager.bluetoothBlocked = !on;
        BluezQt.Manager.adapters.forEach((adapter) => adapter.powered = on);
    }
}
