import QtQuick

// The volume of the default output.
Item {
    id: audio

    // As far as Plasma's own slider goes when it is allowed to go above 100%.
    readonly property int maximum: 150
    readonly property var sink: volume.item?.sink ?? null
    readonly property bool available: sink !== null
    readonly property bool muted: sink?.muted ?? false
    readonly property int percent: available ? Math.max(0, Math.min(maximum, Math.round(sink.volume / volume.item.normalVolume * 100))) : 0

    function setPercent(value) {
        if (!available)
            return ;

        sink.muted = false;
        sink.volume = Math.round(volume.item.normalVolume * Math.max(0, Math.min(maximum, value)) / 100);
    }

    function toggleMute() {
        if (available)
            sink.muted = !sink.muted;
        else
            volume.item?.muteEverything();
    }

    // small: by one percent, else by what is set in Plasma.
    function step(up, small) {
        volume.item?.step(up, small);
    }

    Optional {
        id: volume

        backend: "Volume"
    }
}
