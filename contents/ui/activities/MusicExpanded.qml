import QtQuick
import ".."
import "../theme"

Item {
    id: page

    required property var media
    readonly property bool timed: media.length > 0

    Artwork {
        id: artwork

        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: Theme.padding
        width: Theme.px(60)
        height: Theme.px(60)
        radius: Theme.radiusPicture
        source: page.media.artwork
        glyph: "music"
        glyphColor: page.media.accent
    }

    Column {
        anchors.left: artwork.right
        anchors.leftMargin: Theme.px(14)
        anchors.right: bars.left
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
            text: page.media.subtitle
            color: Theme.textMuted
            font.pixelSize: Theme.fontPill
            elide: Text.ElideRight
            maximumLineCount: 1
        }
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

    ProgressBar {
        id: progress

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: artwork.bottom
        anchors.leftMargin: Theme.padding
        anchors.rightMargin: Theme.padding
        anchors.topMargin: Theme.px(14)
        height: Theme.px(4)
        visible: page.timed
        value: page.media.progress
        color: page.media.accent
    }

    PlasmaLabel {
        anchors.left: progress.left
        anchors.verticalCenter: controls.verticalCenter
        visible: page.timed
        text: page.media.formatTime(page.media.position)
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
    }
}
