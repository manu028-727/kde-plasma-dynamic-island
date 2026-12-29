import QtQuick
import org.kde.kdeconnect as KDEConnect

// The commands that were set up on another computer.
QtObject {
    id: list

    required property string deviceId
    property var commands: []
    readonly property var remote: KDEConnect.RemoteCommandsDbusInterfaceFactory.create(deviceId)

    function run(key) {
        remote.triggerCommand(key);
    }

    function collect() {
        const found = [];
        for (let i = 0; i < entries.count; ++i) {
            if (entries.objectAt(i))
                found.push({ "key": entries.objectAt(i).key, "name": entries.objectAt(i).name });

        }
        commands = found;
    }

    readonly property Instantiator entries: Instantiator {
        id: entries

        model: KDEConnect.RemoteCommandsModel {
            deviceId: list.deviceId
        }
        onObjectAdded: Qt.callLater(list.collect)
        onObjectRemoved: Qt.callLater(list.collect)

        delegate: QtObject {
            readonly property string key: model.key ?? ""
            readonly property string name: model.name ?? ""

            onNameChanged: Qt.callLater(list.collect)
        }
    }
}
