import QtQuick

// Which accent the island wants: the one that has been set, or the one of the song. Between two
// songs there is often a moment without a picture, and it must not flash up in its own colour.
Item {
    id: choice

    required property color base
    // Transparent if there is no song, or no colour in its cover.
    property color song: "transparent"
    property color held: "transparent"
    readonly property color wanted: held.a > 0 ? held : base

    function follow() {
        if (song.a > 0) {
            letGo.stop();
            held = song;
        } else if (held.a > 0) {
            letGo.restart();
        }
    }

    onSongChanged: follow()
    Component.onCompleted: follow()

    Timer {
        id: letGo

        interval: 700
        onTriggered: choice.held = "transparent"
    }
}
