import QtQuick

// Whether something is listening, and how loud the microphone is.
Item {
    id: microphone

    readonly property var source: backend.item?.source ?? null
    readonly property bool available: source !== null
    readonly property bool muted: source?.muted ?? false
    readonly property int percent: available ? Math.max(0, Math.min(100, Math.round(source.volume / backend.item.normalVolume * 100))) : 0

    function setPercent(value) {
        if (!available)
            return ;

        source.muted = false;
        source.volume = Math.round(backend.item.normalVolume * Math.max(0, Math.min(100, value)) / 100);
    }

    function toggleMute() {
        if (available)
            source.muted = !source.muted;

    }

    readonly property var apps: backend.item?.apps ?? []
    readonly property bool inUse: apps.length > 0
    readonly property string description: {
        const names = apps.filter((name) => name.length > 0);
        if (!inUse)
            return "";
        const text = names.length > 0 ? i18n("Microphone in use by %1", names.join(", ")) : i18n("Microphone in use");
        return muted ? text + ". " + i18n("Muted") : text;
    }

    Optional {
        id: backend

        backend: "Microphone"
    }
}
