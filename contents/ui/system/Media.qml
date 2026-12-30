import QtQuick
import org.kde.plasma.private.mpris as Mpris
import "../theme"
import "PlaybackClock.js" as PlaybackClock
import "PlayerChoice.js" as PlayerChoice

// What is playing: the player that plays, else the one used last.
Item {
    id: media

    // On another device of KDE Connect instead of this computer, and the names of all of them.
    property bool remote: false
    property string device: ""
    property var deviceNames: []

    onDeviceChanged: choosePlayer()
    onDeviceNamesChanged: choosePlayer()

    // Off while nobody can see the position, so the player isn't asked for it.
    property bool watched: true
    // Where the song was, as it was saved, so the progress goes on after a restart.
    property string savedText: ""

    signal saveRequested(string text)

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
        "identity": nameOf(current),
        "artwork": String(current.artUrl ?? ""),
        "length": lengthOf(current)
    }

    // Some players give a live stream the largest number there is.
    function lengthOf(player) {
        const said = Number(player.length ?? 0);
        return said > 0 && said < 7 * 86400e6 ? said : 0;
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
    readonly property double startedAt: Date.now()

    function setClock(changed) {
        clock = PlaybackClock.repeat(changed, length, Date.now());
        position = PlaybackClock.at(clock, length, Date.now());
    }

    function followSong() {
        const now = Date.now();
        const song = [track, artistName, album].join("\n");
        if (current !== clockPlayer || song !== clockSong)
            seekTimer.stop();

        if (current !== clockPlayer) {
            // Only right after a restart. Later on, the player has been started anew as well.
            const before = now - startedAt < 10000 ? PlaybackClock.restore(savedText, songId(song), current.position, playing, length, now) : null;
            setClock(PlaybackClock.setRate(before ?? PlaybackClock.start(current.position, playing, now), rate, now));
            saveTimer.restart();
        } else if (song !== clockSong) {
            setClock(PlaybackClock.nextSong(clock, now));
            saveTimer.restart();
            // Plasma only does this if the player numbers its songs.
            current.updatePosition();
        }
        clockPlayer = current;
        clockSong = song;
    }

    onReportedChanged: {
        // Another player's position comes with followSong().
        if (!current || current !== clockPlayer)
            return ;

        const expected = PlaybackClock.at(clock, length, Date.now());
        setClock(PlaybackClock.report(clock, reported, Date.now()));
        // Not every second, only when it jumps.
        if (Math.abs(reported - expected) > 2000000)
            saveTimer.restart();

    }
    onPlayingChanged: {
        setClock(PlaybackClock.play(clock, playing, Date.now()));
        saveTimer.restart();
    }
    onRateChanged: setClock(PlaybackClock.setRate(clock, rate, Date.now()))

    // Enough to recognise the song, without writing down what is listened to.
    function songId(song) {
        return Qt.md5((current?.objectName ?? "") + "\n" + song);
    }

    // A moment later, when the player has said everything about it.
    Timer {
        id: saveTimer

        interval: 1000
        onTriggered: {
            if (media.current)
                media.saveRequested(PlaybackClock.save(media.clock, media.songId(media.clockSong)));

        }
    }

    // ---- Jumping ----

    readonly property bool canSeek: active && length > 0 && (current?.canSeek ?? false)
    // How it was before the jump, and what the player said then.
    property var clockBefore: null
    property real reportedBefore: 0

    // In microseconds.
    function seek(to) {
        if (!canSeek)
            return ;

        const now = Date.now();
        if (!seekTimer.running) {
            clockBefore = clock;
            reportedBefore = reported;
        }
        setClock(PlaybackClock.jump(clock, Math.max(0, Math.min(length, to)), now));
        current.position = Math.round(position);
        seekTimer.restart();
        saveTimer.restart();
    }

    // Some players say they can do it and don't. Then the song goes on where it was.
    Timer {
        id: seekTimer

        interval: 1500
        onTriggered: {
            if (media.current && media.current === media.clockPlayer && media.reported === media.reportedBefore)
                media.setClock(media.clockBefore);

        }
    }

    readonly property string title: track || identity || i18n("Media")
    readonly property string subtitle: artistName || album || identity

    // ---- The picture. A new one is loaded first and then fades in over the old one. ----

    property string picture: ""
    property string pictureBefore: ""
    property real pictureBlend: 1

    onArtworkChanged: {
        if (artwork.length === 0) {
            blending.stop();
            picture = "";
            pictureBefore = "";
            pictureBlend = 1;
        } else {
            Qt.callLater(takePicture);
        }
    }

    function takePicture() {
        if (loader.status !== Image.Ready || artwork.length === 0 || picture === artwork)
            return ;

        pictureBefore = picture;
        pictureBlend = 0;
        picture = artwork;
        blending.restart();
    }

    // They stay loaded here, so every Artwork.qml has them at once.
    Image {
        id: loader

        visible: false
        asynchronous: true
        source: media.artwork
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(256, 256)
        onStatusChanged: {
            if (status === Image.Ready)
                media.takePicture();
            else if (status === Image.Error)
                media.picture = "";

        }
    }

    Image {
        visible: false
        source: media.pictureBefore
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(256, 256)
    }

    NumberAnimation {
        id: blending

        target: media
        property: "pictureBlend"
        to: 1
        duration: Theme.fadeInDuration
        easing.type: Easing.InOutQuad
        onFinished: media.pictureBefore = ""
    }

    // Taken from the picture, by ArtColor.qml.
    property color artworkColor: "transparent"
    property color accent: artworkColor.a > 0 ? artworkColor : Theme.steadyAccent

    Behavior on accent {
        ColorAnimation {
            duration: Theme.fadeInDuration
        }
    }

    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0

    readonly property bool canGoPrevious: current?.canGoPrevious ?? false
    readonly property bool canGoNext: current?.canGoNext ?? false
    readonly property bool canPlayPause: (current?.canPlay ?? false) || (current?.canPause ?? false)

    // Only players that have these say how they are set.
    readonly property bool canShuffle: active && (current?.canControl ?? false) && (current?.shuffle ?? Mpris.ShuffleStatus.Unknown) !== Mpris.ShuffleStatus.Unknown
    readonly property bool shuffled: current?.shuffle === Mpris.ShuffleStatus.On
    readonly property bool canRepeat: active && (current?.canControl ?? false) && (current?.loopStatus ?? Mpris.LoopStatus.Unknown) !== Mpris.LoopStatus.Unknown
    readonly property bool repeatsAll: current?.loopStatus === Mpris.LoopStatus.Playlist
    readonly property bool repeatsOne: current?.loopStatus === Mpris.LoopStatus.Track
    // Whether its window can be brought to the front.
    readonly property bool canRaise: active && (current?.canRaise ?? false)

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

    function toggleShuffle() {
        if (canShuffle)
            current.shuffle = shuffled ? Mpris.ShuffleStatus.Off : Mpris.ShuffleStatus.On;

    }

    // Not at all, everything, this song.
    function cycleRepeat() {
        if (canRepeat)
            current.loopStatus = repeatsOne ? Mpris.LoopStatus.None : repeatsAll ? Mpris.LoopStatus.Track : Mpris.LoopStatus.Playlist;

    }

    function raise() {
        if (canRaise)
            current.Raise();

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

    // By hand, until it quits or another one starts to play while this one doesn't.
    property var picked: null
    // Which one comes next, or null if there is only one.
    property var other: null
    readonly property string otherName: other && nameOf(other) || i18n("Media player")

    function nameOf(player) {
        return PlayerChoice.nameWithout(remote ? device : "", player.identity ?? "");
    }

    function isPlaying(player) {
        return player.playbackStatus === Mpris.PlaybackStatus.Playing;
    }

    function hasSong(player) {
        return isPlaying(player) || player.playbackStatus === Mpris.PlaybackStatus.Paused && (player.track ?? "").length > 0;
    }

    function choosePlayer(changed) {
        const all = [];
        // The first row is the player Plasma picked, which comes again below.
        for (let i = 1; i < players.count; ++i)
            all.push(players.objectAt(i)?.container);
        const found = remote ? PlayerChoice.ofDevice(all, device, deviceNames, isPlaying) : all.filter(PlayerChoice.isLocal);
        if (picked && (!found.includes(picked) || changed && changed !== picked && isPlaying(changed) && !isPlaying(picked)))
            picked = null;

        current = PlayerChoice.choose(found, current, isPlaying, picked);
        other = PlayerChoice.after(found, current, hasSong);
    }

    function switchPlayer() {
        if (!other)
            return ;

        picked = other;
        choosePlayer();
    }

    // Not later: Plasma deletes a player right after it is removed here.
    Instantiator {
        id: players

        model: Mpris.Mpris2Model {
        }
        delegate: QtObject {
            required property var container
            readonly property int status: container?.playbackStatus ?? Mpris.PlaybackStatus.Unknown

            onStatusChanged: media.choosePlayer(container)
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
