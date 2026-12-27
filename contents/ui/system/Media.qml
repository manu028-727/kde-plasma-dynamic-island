import QtQuick
import org.kde.plasma.private.mpris as Mpris

// What is playing. Plasma picks the player: the one that plays, else the one used last.
Item {
    id: media

    // Off while nobody can see the position, so the player isn't asked for it.
    property bool watched: true

    readonly property var current: mpris.currentPlayer
    readonly property int status: current?.playbackStatus ?? Mpris.PlaybackStatus.Unknown
    readonly property bool playing: status === Mpris.PlaybackStatus.Playing
    // Browsers and idle players stay registered with nothing to show.
    readonly property bool hasMetadata: track.length > 0 || artistName.length > 0 || album.length > 0 || String(artwork).length > 0 || length > 0
    readonly property bool active: current !== null && (playing || status !== Mpris.PlaybackStatus.Stopped && hasMetadata)

    readonly property string track: current?.track ?? ""
    readonly property string artistName: current?.artist ?? ""
    readonly property string album: current?.album ?? ""
    readonly property string identity: current?.identity ?? ""
    readonly property string title: track || identity || i18n("Media")
    readonly property string subtitle: artistName || album || identity
    readonly property var artwork: current?.artUrl ?? ""

    // In microseconds.
    readonly property real length: current?.length ?? 0
    readonly property real position: current?.position ?? 0
    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0

    readonly property bool canGoPrevious: current?.canGoPrevious ?? false
    readonly property bool canGoNext: current?.canGoNext ?? false
    readonly property bool canPlayPause: (current?.canPlay ?? false) || (current?.canPause ?? false)

    // Something started, stopped, or another track came on.
    signal changed()

    function previous() {
        if (active && canGoPrevious)
            current.Previous();
    }

    function playPause() {
        if (active && canPlayPause)
            current.PlayPause();
    }

    function next() {
        if (active && canGoNext)
            current.Next();
    }

    function stepVolume(up) {
        current.changeVolume(up ? 0.04 : -0.04, true);
    }

    function formatTime(microseconds) {
        const seconds = Math.max(0, Math.floor(microseconds / 1000000));
        return Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0");
    }

    // Later, when "active" and the texts have been updated as well.
    onCurrentChanged: Qt.callLater(changed)
    onStatusChanged: Qt.callLater(changed)
    onTrackChanged: Qt.callLater(changed)

    Mpris.Mpris2Model {
        id: mpris
    }

    // Players don't announce their position.
    Timer {
        interval: 1000
        repeat: true
        running: media.active && media.playing && media.watched
        triggeredOnStart: true
        onTriggered: media.current.updatePosition()
    }
}
