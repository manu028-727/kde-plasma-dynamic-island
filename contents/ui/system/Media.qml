import QtQuick
import org.kde.plasma.private.mpris as Mpris
import "../theme"
import "PlaybackClock.js" as PlaybackClock
import "PlayerChoice.js" as PlayerChoice

// What is playing: the player that plays, else the one used last.
Item {
    id: media

    // Off while nobody can see the position, so the player isn't asked for it.
    property bool watched: true

    property var current: null
    readonly property int status: current?.playbackStatus ?? Mpris.PlaybackStatus.Unknown
    readonly property bool playing: status === Mpris.PlaybackStatus.Playing
    // Browsers and idle players stay registered with nothing to show.
    readonly property bool hasMetadata: track.length > 0 || artistName.length > 0 || album.length > 0 || artwork.length > 0 || length > 0
    readonly property bool present: current !== null && (playing || status !== Mpris.PlaybackStatus.Stopped && hasMetadata)
    // Some players stop for a moment between two songs.
    readonly property bool active: present || current !== null && betweenSongs.running

    onPresentChanged: {
        if (!present)
            betweenSongs.restart();

    }

    Timer {
        id: betweenSongs

        interval: 700
    }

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
        "length": current.length ?? 0
    }

    onDetailsChanged: {
        if (!details)
            return ;

        Object.assign(media, details);
        followSong();
    }

    // ---- Where the song is, see PlaybackClock.js ----

    readonly property real reported: current?.position ?? 0
    readonly property real rate: current?.rate ?? 1
    property var clock: PlaybackClock.start(0, false, 0)
    property var clockPlayer: null
    property string clockSong: ""

    function setClock(changed) {
        clock = PlaybackClock.repeat(changed, length, Date.now());
        position = PlaybackClock.at(clock, length, Date.now());
    }

    function followSong() {
        const song = [track, artistName, album].join("\n");
        if (current !== clockPlayer) {
            setClock(PlaybackClock.setRate(PlaybackClock.start(current.position, playing, Date.now()), rate, Date.now()));
        } else if (song !== clockSong) {
            setClock(PlaybackClock.nextSong(clock, Date.now()));
            // Plasma only does this if the player numbers its songs.
            current.updatePosition();
        }
        clockPlayer = current;
        clockSong = song;
    }

    onReportedChanged: {
        // Another player's position comes with followSong().
        if (current && current === clockPlayer)
            setClock(PlaybackClock.report(clock, reported, Date.now()));

    }
    onPlayingChanged: setClock(PlaybackClock.play(clock, playing, Date.now()))
    onRateChanged: setClock(PlaybackClock.setRate(clock, rate, Date.now()))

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
        if (!active || !canPlayPause)
            return ;

        // Plasma only passes this on if the player can do both, and some say they can't pause
        // while they are paused.
        if (current.canPlay && current.canPause)
            current.PlayPause();
        else if (playing)
            current.Pause();
        else
            current.Play();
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
        const minutes = Math.floor(seconds / 60);
        const rest = String(seconds % 60).padStart(2, "0");
        return minutes < 60 ? minutes + ":" + rest : Math.floor(minutes / 60) + ":" + String(minutes % 60).padStart(2, "0") + ":" + rest;
    }

    function tell() {
        if (present)
            changed();

    }

    // Later, when "present" and the texts have been updated as well.
    onCurrentChanged: Qt.callLater(tell)
    onStatusChanged: Qt.callLater(tell)
    onTrackChanged: Qt.callLater(tell)

    // ---- Which player, see PlayerChoice.js ----

    function choosePlayer() {
        const found = [];
        // The first row is the player Plasma picked, which comes again below.
        for (let i = 1; i < players.count; ++i)
            found.push(players.objectAt(i)?.container);
        current = PlayerChoice.choose(found, current, (player) => {
            return player.playbackStatus === Mpris.PlaybackStatus.Playing;
        });
    }

    // Not later: Plasma deletes a player right after it is removed here.
    Instantiator {
        id: players

        model: Mpris.Mpris2Model {
        }
        delegate: QtObject {
            required property var container
            readonly property int status: container?.playbackStatus ?? Mpris.PlaybackStatus.Unknown

            onStatusChanged: media.choosePlayer()
        }
        onObjectAdded: media.choosePlayer()
        onObjectRemoved: media.choosePlayer()
    }

    // Players don't announce their position.
    Timer {
        interval: 1000
        repeat: true
        running: media.active && media.playing && media.watched
        triggeredOnStart: true
        onTriggered: {
            media.setClock(media.clock);
            media.current.updatePosition();
        }
    }
}
