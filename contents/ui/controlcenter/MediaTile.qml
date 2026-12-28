import QtQuick
import ".."
import "../activities"
import "../theme"

// What is playing, whatever else the pill shows.
Item {
    id: tile

    required property var media
    readonly property bool pictureOnly: width < 140 || height < 62
    readonly property bool large: !pictureOnly && height >= 130 && width >= 190
    readonly property int pictureSize: pictureOnly ? Math.min(width, height) - 16 : large ? 56 : Math.min(56, height - 2 * Theme.tilePadding)

    Accessible.role: Accessible.Grouping
    Accessible.name: media.active ? media.title + ". " + media.subtitle : i18n("No activity")

    Artwork {
        id: picture

        x: tile.pictureOnly ? (tile.width - width) / 2 : Theme.tilePadding
        y: tile.large && tile.media.active ? Theme.tilePadding : (tile.height - height) / 2
        width: tile.pictureSize
        height: width
        radius: Theme.radiusPicture
        source: tile.media.active ? tile.media.artwork : ""
        glyph: "music"
        glyphColor: tile.media.active ? tile.media.accent : Theme.textFaint

        // Too small for buttons, so the picture is one.
        MouseArea {
            anchors.fill: parent
            enabled: tile.pictureOnly && tile.media.canPlayPause
            onClicked: tile.media.playPause()
        }
    }

    Column {
        visible: !tile.pictureOnly
        anchors.left: picture.right
        anchors.leftMargin: 12
        anchors.right: side.visible ? side.left : parent.right
        anchors.rightMargin: Theme.tilePadding
        anchors.verticalCenter: picture.verticalCenter
        spacing: 1

        PlasmaLabel {
            width: parent.width
            text: tile.media.active ? tile.media.title : i18n("Nothing playing")
            color: tile.media.active ? Theme.text : Theme.textMuted
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: text.length > 0
            text: tile.media.active ? tile.media.subtitle : ""
            color: Theme.textMuted
            font.pixelSize: Theme.fontBody
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    // The player's buttons beside the text, or below it.
    MediaControls {
        id: side

        visible: !tile.pictureOnly && !tile.large && tile.media.active && tile.width >= 250
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        small: true
        media: tile.media
    }

    ProgressBar {
        id: progress

        visible: tile.large && tile.media.active && tile.media.length > 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: picture.bottom
        anchors.margins: Theme.tilePadding
        value: tile.media.progress
        color: tile.media.accent
    }

    MediaControls {
        id: below

        visible: tile.large && tile.media.active
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        media: tile.media
    }

    PlasmaLabel {
        visible: below.visible && tile.width >= 280
        anchors.left: parent.left
        anchors.leftMargin: Theme.tilePadding
        anchors.right: below.left
        anchors.rightMargin: 6
        anchors.verticalCenter: below.verticalCenter
        text: tile.media.identity || i18n("Media player")
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
        elide: Text.ElideRight
    }
}
