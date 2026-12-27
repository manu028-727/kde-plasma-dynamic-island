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
        // Without the Bluetooth service, bluetoothctl waits for it forever.
        commands.run("timeout 3 bluetoothctl show", (text) => controller = BluetoothCtl.parseController(text));
        commands.run("timeout 3 bluetoothctl devices Connected", (text) => devices = BluetoothCtl.parseDevices(text));
    }

    function togglePower() {
        commands.run("timeout 5 bluetoothctl power " + (powered ? "off" : "on"));
        refreshTimer.restart();
    }

    Timer {
        id: refreshTimer

        interval: 900
        onTriggered: bluetooth.refresh()
    }
}
