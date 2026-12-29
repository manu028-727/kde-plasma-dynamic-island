import QtQuick
import org.kde.plasma.private.volume

// The one stream that applications play their notification sounds in.
QtObject {
    id: sounds

    property QtObject stream: null
    readonly property bool muted: stream?.muted ?? false

    function setMuted(on) {
        stream?.mute(on);
    }

    readonly property Instantiator streams: Instantiator {
        model: StreamRestoreModel {
        }
        onObjectAdded: (index, object) => {
            if (object.name === "sink-input-by-media-role:event")
                sounds.stream = object;

        }
        onObjectRemoved: (index, object) => {
            if (sounds.stream === object)
                sounds.stream = null;

        }

        delegate: QtObject {
            readonly property string name: model.Name ?? ""
            readonly property bool muted: model.Muted ?? false

            function mute(on) {
                model.Muted = on;
            }
        }
    }
}
