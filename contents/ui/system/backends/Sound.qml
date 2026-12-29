import QtQuick
import org.kde.plasma.private.volume

// The outputs and what plays on them, from plasma-pa. Its models change by themselves.
QtObject {
    id: backend

    property var outputs: []
    property var streams: []

    // As in Plasma's own list: not the stand-in for "no output", nor a socket with nothing in
    // it. Made up outputs, such as those of effects, only while they are in use.
    function isShown(device) {
        if (!device || device.name === "auto_null")
            return false;
        if (device.virtualDevice && !device.default)
            return false;

        const ports = Array.from(device.ports ?? []);
        return !(ports.length === 1 && ports[0].availability === Port.Unavailable);
    }

    function objectsIn(list) {
        const found = [];
        for (let i = 0; i < list.count; ++i)
            found.push(list.objectAt(i)?.object);

        return found;
    }

    function recount() {
        outputs = objectsIn(sinks).filter(isShown);
        streams = objectsIn(inputs).filter((stream) => stream && !stream.virtualStream && stream.hasVolume);
    }

    readonly property Instantiator sinks: Instantiator {
        model: SinkModel {
        }
        delegate: QtObject {
            readonly property var object: model.PulseObject
            readonly property string state: [object?.default, object?.virtualDevice, Array.from(object?.ports ?? []).map((port) => port.availability)].join()

            onStateChanged: Qt.callLater(backend.recount)
        }
        onObjectAdded: Qt.callLater(backend.recount)
        onObjectRemoved: backend.recount()
    }
    readonly property Instantiator inputs: Instantiator {
        model: SinkInputModel {
        }
        delegate: QtObject {
            readonly property var object: model.PulseObject
            readonly property string state: [object?.virtualStream, object?.hasVolume].join()

            onStateChanged: Qt.callLater(backend.recount)
        }
        onObjectAdded: Qt.callLater(backend.recount)
        onObjectRemoved: backend.recount()
    }
}
