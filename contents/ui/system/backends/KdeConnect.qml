import QtQuick
import org.kde.kdeconnect as KDEConnect

// The devices that KDE Connect knows, each a DeviceLink.qml.
QtObject {
    id: backend

    property var devices: []

    function collect() {
        const found = [];
        for (let i = 0; i < entries.count; ++i) {
            if (entries.objectAt(i))
                found.push(entries.objectAt(i));

        }
        devices = found;
    }

    readonly property Instantiator entries: Instantiator {
        id: entries

        model: KDEConnect.DevicesModel {
        }
        onObjectAdded: Qt.callLater(backend.collect)
        onObjectRemoved: Qt.callLater(backend.collect)

        // The model fills in its deviceId.
        delegate: DeviceLink {
        }
    }
}
