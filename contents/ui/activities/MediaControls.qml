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
    readonly property bool wide: complete && (media.canShuffle || media.canRepeat)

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
            opacity: controls.media.canShuffle ? 1 : 0
            enabled: controls.media.canShuffle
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
            enabled: controls.media.canGoPrevious
            onClicked: controls.media.previous()
        }

        IslandButton {
            anchors.verticalCenter: parent.verticalCenter
            glyph: controls.media.playing ? "pause" : "play"
            emphasized: true
            size: controls.small ? Theme.px(32) : Theme.px(40)
            tooltipText: controls.media.playing ? i18n("Pause") : i18n("Play")
            enabled: controls.media.canPlayPause
            onClicked: controls.media.playPause()
        }

        IslandButton {
            anchors.verticalCenter: parent.verticalCenter
            glyph: "next"
            bare: true
            size: controls.small ? Theme.px(28) : Theme.px(36)
            tooltipText: i18n("Next")
            enabled: controls.media.canGoNext
            onClicked: controls.media.next()
        }

        IslandButton {
            anchors.verticalCenter: parent.verticalCenter
            visible: controls.wide
            opacity: controls.media.canRepeat ? 1 : 0
            enabled: controls.media.canRepeat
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
