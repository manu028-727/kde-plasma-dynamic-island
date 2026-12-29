import QtQuick
import ".."
import "../theme"

Item {
    id: page

    required property var media
    required property var levels
    readonly property bool timed: media.length > 0
    // Scrolling here changes the volume, so it is shown here as well.
    readonly property bool showsVolume: levels.showing && levels.kind === "volume"

    Cover {
        id: artwork

        media: page.media

        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: Theme.padding
        width: Theme.px(60)
        height: Theme.px(60)
    }

    Column {
        anchors.left: artwork.right
        anchors.leftMargin: Theme.px(14)
        anchors.right: other.visible ? other.left : bars.left
        anchors.rightMargin: Theme.px(12)
        anchors.verticalCenter: artwork.verticalCenter
        spacing: 1

        PlasmaLabel {
            width: parent.width
            text: page.media.title
            color: Theme.text
            font.pixelSize: Theme.fontLarge
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: text.length > 0
            text: page.showsVolume ? page.levels.title + " " + page.levels.text : page.media.subtitle
            color: Theme.textMuted
            font.pixelSize: Theme.fontPill
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    IslandButton {
        id: other

        anchors.right: bars.left
        anchors.rightMargin: Theme.px(10)
        anchors.verticalCenter: artwork.verticalCenter
        visible: page.media.other !== null
        glyph: "swap"
        bare: true
        size: Theme.px(30)
        tooltipText: i18n("Show %1", page.media.otherName)
        onClicked: page.media.switchPlayer()
    }

    AudioBars {
        id: bars

        anchors.right: parent.right
        anchors.rightMargin: Theme.padding + Theme.px(2)
        anchors.verticalCenter: artwork.verticalCenter
        width: Theme.px(22)
        height: Theme.px(20)
        playing: page.media.playing
        color: page.media.accent
    }

    SeekBar {
        id: progress

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: artwork.bottom
        anchors.leftMargin: Theme.padding
        anchors.rightMargin: Theme.padding
        anchors.topMargin: Theme.px(14)
        height: Theme.px(4)
        visible: page.timed
        media: page.media
    }

    PlasmaLabel {
        anchors.left: progress.left
        anchors.verticalCenter: controls.verticalCenter
        visible: page.timed
        text: page.media.formatTime(progress.shownPosition)
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }

    PlasmaLabel {
        anchors.right: progress.right
        anchors.verticalCenter: controls.verticalCenter
        visible: page.timed
        text: page.media.formatTime(page.media.length)
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }

    MediaControls {
        id: controls

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.px(10)
        media: page.media
        complete: true
    }
}
