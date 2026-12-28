import QtQuick
import ".."
import "../theme"

// Previous, play or pause, and next.
Item {
    id: controls

    required property var media
    property bool small: false

    implicitWidth: row.width
    implicitHeight: row.height

    // A click on a button that is switched off must not go through.
    MouseArea {
        anchors.fill: parent
    }

    Row {
        id: row

        spacing: controls.small ? Theme.px(2) : Theme.px(10)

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
    }
}
