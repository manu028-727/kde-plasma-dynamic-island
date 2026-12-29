import QtQuick
import org.kde.kdeconnect as KDEConnect
import "../DeviceState.js" as DeviceState

// One device of KDE Connect, from its own QML module. Everything here changes by itself.
// What a device can do depends on it and on its settings, and is only known while it is there.
QtObject {
    id: link

    required property string deviceId
    // Created here, so it belongs to this object. The one in the model belongs to KDE Connect.
    readonly property var device: KDEConnect.DeviceDbusInterfaceFactory.create(deviceId)

    readonly property string name: device?.name ?? ""
    // "phone", "tablet", "desktop", "laptop" or "tv"
    readonly property string type: device?.type ?? ""
    readonly property bool reachable: device?.isReachable ?? false
    readonly property bool paired: device?.isPaired ?? false

    // -1 if there is no battery or nobody knows.
    readonly property int charge: batteryPlugin.available ? DeviceState.chargeOf(battery) : -1
    readonly property bool charging: charge >= 0 && battery.isCharging

    readonly property bool canPing: pingPlugin.available
    readonly property bool canRing: ringPlugin.available
    readonly property bool canSend: sharePlugin.available
    readonly property bool canSendClipboard: clipboardPlugin.available
    readonly property bool hasFiles: filesPlugin.available
    // { key, name } each, as they were set up over there.
    readonly property var commands: commandsPlugin.available ? commandList.item?.commands ?? [] : []

    function ping() {
        device.pluginCall("ping", "sendPing");
    }

    function ring() {
        KDEConnect.FindMyPhoneDbusInterfaceFactory.create(deviceId).ring();
    }

    function sendFiles(urls) {
        share?.shareUrls(urls.map(String));
    }

    function sendText(text) {
        share?.shareText(text);
    }

    function sendClipboard() {
        KDEConnect.ClipboardDbusInterfaceFactory.create(deviceId).sendClipboard();
    }

    // In the file manager. KDE Connect says what is wrong if it can't.
    function openFiles() {
        KDEConnect.SftpDbusInterfaceFactory.create(deviceId).startBrowsing();
    }

    function run(key) {
        commandList.item?.run(key);
    }

    component Plugin: KDEConnect.PluginChecker {
        device: link.device
    }

    property var battery: null
    property var share: null

    readonly property Plugin batteryPlugin: Plugin {
        pluginName: "battery"
        onAvailableChanged: link.battery = available ? KDEConnect.DeviceBatteryDbusInterfaceFactory.create(link.deviceId) : null
    }
    readonly property Plugin sharePlugin: Plugin {
        pluginName: "share"
        onAvailableChanged: link.share = available ? KDEConnect.ShareDbusInterfaceFactory.create(link.deviceId) : null
    }
    readonly property Plugin pingPlugin: Plugin {
        pluginName: "ping"
    }
    readonly property Plugin ringPlugin: Plugin {
        pluginName: "findmyphone"
    }
    readonly property Plugin clipboardPlugin: Plugin {
        pluginName: "clipboard"
    }
    // iPhones and other computers don't share theirs, and on Android it can be switched off.
    readonly property Plugin filesPlugin: Plugin {
        pluginName: "sftp"
    }
    readonly property Plugin commandsPlugin: Plugin {
        pluginName: "remotecommands"
        onAvailableChanged: {
            if (available)
                commandList.load();

        }
    }
    readonly property QtObject commandList: QtObject {
        id: commandList

        property QtObject item: null

        function load() {
            if (item)
                return ;

            const component = Qt.createComponent("DeviceCommands.qml");
            if (component.status === Component.Ready)
                item = component.createObject(link, { "deviceId": link.deviceId });

        }
    }
}
