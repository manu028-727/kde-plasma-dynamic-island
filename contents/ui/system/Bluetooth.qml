import QtQuick
import "BluetoothCtl.js" as BluetoothCtl

// The Bluetooth adapter and what is connected to it, as bluetoothctl reports it when
// refresh() is called.
Item {
    id: bluetooth

    required property Commands commands

    property var controller: BluetoothCtl.parseController("")
    property var devices: []
    readonly property bool available: controller.available
    readonly property bool powered: controller.powered

    readonly property string summary: {
        if (!available)
            return i18n("No adapter");
        if (!powered)
            return i18n("Off");
        if (devices.length === 0)
            return i18n("On");
        return devices.length === 1 ? devices[0] : i18np("%1 device", "%1 devices", devices.length);
    }
    readonly property string detail: {
        if (!available)
            return i18n("Bluetooth adapter unavailable");
        if (!powered)
            return i18n("Radio disabled");
        if (devices.length > 0)
            return devices.join("\n");
        return controller.name.length > 0 ? controller.name : i18n("No connected devices");
    }

    function refresh() {
        commands.run("bluetoothctl show", (text) => controller = BluetoothCtl.parseController(text));
        commands.run("bluetoothctl devices Connected", (text) => devices = BluetoothCtl.parseDevices(text));
    }

    function togglePower() {
        commands.run(powered ? "bluetoothctl power off" : "bluetoothctl power on");
        refreshTimer.restart();
    }

    Timer {
        id: refreshTimer

        interval: 900
        onTriggered: bluetooth.refresh()
    }
}
