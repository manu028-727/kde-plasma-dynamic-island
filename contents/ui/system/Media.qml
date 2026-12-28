import QtQuick
import org.kde.plasma.private.mpris as Mpris
import "../theme"

// What is playing. Plasma picks the player: the one that plays, else the one used last.
Item {
    id: media

    // Off while nobody can see the position, so the player isn't asked for it.
    property bool watched: true

    readonly property var current: mpris.currentPlayer
    readonly property int status: current?.playbackStatus ?? Mpris.PlaybackStatus.Unknown
    readonly property bool playing: status === Mpris.PlaybackStatus.Playing
    // Browsers and idle players stay registered with nothing to show.
    readonly property bool hasMetadata: track.length > 0 || artistName.length > 0 || album.length > 0 || artwork.length > 0 || length > 0
    readonly property bool active: current !== null && (playing || status !== Mpris.PlaybackStatus.Stopped && hasMetadata)

    // These keep what was there last when the player quits, so the island can fade out with it.
    property string track: ""
    property string artistName: ""
    property string album: ""
    property string identity: ""
    property string artwork: ""
    // In microseconds.
    property real length: 0
    property real position: 0
    readonly property var details: !current ? null : {
        "track": current.track ?? "",
        "artistName": current.artist ?? "",
        "album": current.album ?? "",
        "identity": current.identity ?? "",
        "artwork": String(current.artUrl ?? ""),
        "length": current.length ?? 0,
        "position": current.position ?? 0
    }

    onDetailsChanged: {
        if (details)
            Object.assign(media, details);

    }

    readonly property string title: track || identity || i18n("Media")
    readonly property string subtitle: artistName || album || identity

    // Taken from the picture, by ArtColor.qml.
    property color artworkColor: "transparent"
    readonly property color accent: artworkColor.a > 0 ? artworkColor : Theme.sea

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

    readonly property int volumePercent: Math.round((current?.volume ?? 0) * 100)

    // Plasma shows its own pop-up for this if asked to.
    function stepVolume(up, withPlasmaPopup) {
        current.changeVolume(up ? 0.04 : -0.04, withPlasmaPopup);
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
