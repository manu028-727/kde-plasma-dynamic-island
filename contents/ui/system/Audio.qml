import QtQuick
import "DeviceKind.js" as DeviceKind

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

    // ---- Where the sound comes out ----

    // Plasma's objects: { description, default, … }
    readonly property var outputs: sound.item?.outputs ?? []
    readonly property var output: outputs.find((device) => device.default) ?? null

    function nameOf(device) {
        return device?.description || device?.name || "";
    }

    function glyphOf(device) {
        return DeviceKind.outputGlyph(device);
    }

    function useOutput(device) {
        device.default = true;
    }

    function nextOutput() {
        if (outputs.length > 1)
            useOutput(outputs[(outputs.indexOf(output) + 1) % outputs.length]);

    }

    // ---- What plays ----

    // Plasma's objects: { name, client, volume, muted, … }
    readonly property var streams: sound.item?.streams ?? []

    function appOf(stream) {
        return stream?.client?.name || stream?.name || "";
    }

    // The name of an icon. Many applications don't tell theirs, but it is often called like them.
    function iconOf(stream) {
        const about = stream?.client?.properties ?? {};
        return stream?.iconName || about["application.icon_name"] || about["application.process.binary"] || "audio-volume-high";
    }

    function percentOf(stream) {
        return Math.max(0, Math.round((stream?.volume ?? 0) / (volume.item?.normalVolume ?? 65536) * 100));
    }

    function setPercentOf(stream, value) {
        stream.muted = false;
        stream.volume = Math.round((volume.item?.normalVolume ?? 65536) * Math.max(0, Math.min(100, value)) / 100);
    }

    Optional {
        id: sound

        backend: "Sound"
    }

    Optional {
        id: volume

        backend: "Volume"
    }
}
