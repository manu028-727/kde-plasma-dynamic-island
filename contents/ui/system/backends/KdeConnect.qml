import QtQuick
import org.kde.kdeconnect as KDEConnect

// The devices that KDE Connect knows, each a DeviceLink.qml.
QtObject {
    id: backend

    property var devices: []
    // There have been some.
    property bool known: false

    // KDE Connect's list stays empty if its service has been started anew, for example after an
    // update. Then a new list is needed.
    function renew() {
        if (!known || devices.length > 0)
            return ;

        const before = list;
        list = lists.createObject(backend);
        before?.destroy();
    }

    property QtObject list: lists.createObject(backend)
    readonly property Component lists: Component {
        KDEConnect.DevicesModel {
        }
    }

    function collect() {
        const found = [];
        for (let i = 0; i < entries.count; ++i) {
            if (entries.objectAt(i))
                found.push(entries.objectAt(i));

        }
        devices = found;
        known = known || found.length > 0;
    }

    readonly property Instantiator entries: Instantiator {
        id: entries

        model: backend.list
        onObjectAdded: Qt.callLater(backend.collect)
        onObjectRemoved: Qt.callLater(backend.collect)

        // The model fills in its deviceId.
        delegate: DeviceLink {
        }
    }
}
