import QtQuick
import ".."
import "../theme"

// Previous, play or pause, and next. With room for it also shuffle and repeat, for players that
// have them.
Item {
    id: controls

    required property var media
    property bool small: false
    property bool complete: false
    readonly property bool wide: complete && (can.shuffle || can.repeat)
    readonly property var now: ({
        "previous": media.canGoPrevious,
        "next": media.canGoNext,
        "playPause": media.canPlayPause,
        "playing": media.playing,
        "shuffle": media.canShuffle,
        "repeat": media.canRepeat
    })
    // They stay as they were when the player quits, because then the view fades out with them.
    property var can: now
    property var steady: now

    function follow() {
        if (media.active)
            can = now;

        Qt.callLater(settle);
    }

    // The end of a player and the loss of its buttons come in any order.
    function settle() {
        if (media.active)
            steady = now;

        can = steady;
    }

    onNowChanged: follow()
    Component.onCompleted: {
        can = now;
        steady = now;
    }

    implicitWidth: row.width
    implicitHeight: row.height

    // A click on a button that is switched off must not go through.
    MouseArea {
        anchors.fill: parent
    }

    Row {
        id: row

        spacing: controls.small ? Theme.px(2) : controls.wide ? Theme.px(6) : Theme.px(10)

        // Both keep their place, so that play stays in the middle.
        IslandButton {
            anchors.verticalCenter: parent.verticalCenter
            visible: controls.wide
            opacity: controls.can.shuffle ? 1 : 0
            enabled: controls.can.shuffle
            glyph: "shuffle"
            bare: true
            checkable: true
            checked: controls.media.shuffled
            checkedColor: controls.media.accent
            size: Theme.px(32)
            tooltipText: i18n("Shuffle")
            onClicked: controls.media.toggleShuffle()
        }

        IslandButton {
            anchors.verticalCenter: parent.verticalCenter
            glyph: "previous"
            bare: true
            size: controls.small ? Theme.px(28) : Theme.px(36)
            tooltipText: i18n("Previous")
            enabled: controls.can.previous
            onClicked: controls.media.previous()
        }

        IslandButton {
            anchors.verticalCenter: parent.verticalCenter
            glyph: controls.can.playing ? "pause" : "play"
            emphasized: true
            size: controls.small ? Theme.px(32) : Theme.px(40)
            tooltipText: controls.can.playing ? i18n("Pause") : i18n("Play")
            enabled: controls.can.playPause
            onClicked: controls.media.playPause()
        }

        IslandButton {
            anchors.verticalCenter: parent.verticalCenter
            glyph: "next"
            bare: true
            size: controls.small ? Theme.px(28) : Theme.px(36)
            tooltipText: i18n("Next")
            enabled: controls.can.next
            onClicked: controls.media.next()
        }

        IslandButton {
            anchors.verticalCenter: parent.verticalCenter
            visible: controls.wide
            opacity: controls.can.repeat ? 1 : 0
            enabled: controls.can.repeat
            glyph: controls.media.repeatsOne ? "repeat-one" : "repeat"
            bare: true
            checkable: true
            checked: controls.media.repeatsAll || controls.media.repeatsOne
            checkedColor: controls.media.accent
            size: Theme.px(32)
            tooltipText: controls.media.repeatsOne ? i18n("Repeats this song") : controls.media.repeatsAll ? i18n("Repeats everything") : i18n("Repeat")
            onClicked: controls.media.cycleRepeat()
        }
    }
}
