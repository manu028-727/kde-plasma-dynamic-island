import QtQuick
import org.kde.plasma.private.volume

// Who is recording, from plasma-pa. Its models change by themselves, nothing is polled.
QtObject {
    id: backend

    readonly property var source: PreferredDevice.source
    readonly property int normalVolume: PulseAudio.NormalVolume
    property var apps: []

    function recount() {
        const microphones = [];
        for (let i = 0; i < sources.count; ++i)
            microphones.push(sources.objectAt(i)?.device?.index);

        const found = [];
        for (let i = 0; i < recordings.count; ++i) {
            const stream = recordings.objectAt(i)?.stream;
            // Not what listens to an output, such as visualisers, nor what is paused.
            if (stream && !stream.virtualStream && !stream.corked && microphones.includes(stream.deviceIndex))
                found.push(stream.client?.name || stream.name || "");
        }
        const names = found.filter((name, i) => found.indexOf(name) === i);
        if (JSON.stringify(names) !== JSON.stringify(apps))
            apps = names;
    }

    readonly property Instantiator sources: Instantiator {
        model: SourceModel {
        }
        delegate: QtObject {
            readonly property var device: model.PulseObject
        }
        onObjectAdded: Qt.callLater(backend.recount)
        onObjectRemoved: Qt.callLater(backend.recount)
    }
    readonly property Instantiator recordings: Instantiator {
        model: SourceOutputModel {
        }
        delegate: QtObject {
            readonly property var stream: model.PulseObject
            readonly property string state: [stream?.corked, stream?.virtualStream, stream?.deviceIndex, stream?.client?.name].join()

            onStateChanged: Qt.callLater(backend.recount)
        }
        onObjectAdded: Qt.callLater(backend.recount)
        onObjectRemoved: Qt.callLater(backend.recount)
    }
}
