import QtQuick
import org.kde.plasma.private.volume

// The volume part of plasma-pa, from Plasma 6.1 on.
QtObject {
    readonly property var sink: PreferredDevice.sink
    readonly property int normalVolume: PulseAudio.NormalVolume

    function step(up) {
        if (up)
            GlobalService.volumeUp();
        else
            GlobalService.volumeDown();
    }

    function muteEverything() {
        GlobalService.globalMute();
    }
}
