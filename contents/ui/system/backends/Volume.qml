import QtQuick
import org.kde.plasma.private.volume

// The volume part of plasma-pa, from Plasma 6.1 on.
QtObject {
    readonly property var sink: PreferredDevice.sink
    readonly property int normalVolume: PulseAudio.NormalVolume

    function step(up, small) {
        if (small)
            up ? GlobalService.volumeUpSmall() : GlobalService.volumeDownSmall();
        else
            up ? GlobalService.volumeUp() : GlobalService.volumeDown();
    }

    function muteEverything() {
        GlobalService.globalMute();
    }
}
