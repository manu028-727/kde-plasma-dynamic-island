import QtQuick
import org.kde.kdeconnect as KDEConnect

// The files of a device, from KDE Connect. Many devices don't share theirs: iPhones and other
// computers can't, and on Android it can be switched off.
QtObject {
    id: files

    required property string deviceId
    readonly property bool available: checker.available

    // KDE Connect opens them in the file manager, and says what is wrong if it can't.
    function open() {
        KDEConnect.SftpDbusInterfaceFactory.create(deviceId).startBrowsing();
    }

    readonly property KDEConnect.PluginChecker checker: KDEConnect.PluginChecker {
        pluginName: "sftp"
        device: KDEConnect.DeviceDbusInterfaceFactory.create(files.deviceId)
    }
}
