import QtQuick
import ".."
import "../activities"
import "../theme"

// What is playing, whatever else the pill shows.
Item {
    id: tile

    required property var media
    readonly property bool pictureOnly: width < Theme.px(140) || height < Theme.px(62)
    readonly property bool large: !pictureOnly && height >= Theme.px(130) && width >= Theme.px(190)
    // The song's position fits below the picture.
    readonly property bool timed: !pictureOnly && media.active && media.length > 0 && (large || height >= Theme.px(90) && width >= Theme.px(190))
    readonly property int pictureSize: pictureOnly ? Math.min(width, height) - Theme.px(16) : large ? Theme.px(56) : Math.min(Theme.px(56), height - 2 * Theme.tilePadding)

    Accessible.role: Accessible.Grouping
    Accessible.name: media.active ? media.title + ". " + media.subtitle : i18n("No activity")

    // A little of the picture's colour.
    Rectangle {
        anchors.fill: parent
        radius: Math.min(Theme.radiusTile, width / 2, height / 2)
        opacity: tile.media.active && !tile.pictureOnly ? 1 : 0

        gradient: Gradient {
            orientation: Gradient.Horizontal

            GradientStop {
                position: 0
                color: Qt.alpha(tile.media.accent, 0.2)
            }

            GradientStop {
                position: 0.8
                color: Qt.alpha(tile.media.accent, 0.03)
            }
        }
    }

    Artwork {
        id: picture

        x: tile.pictureOnly ? (tile.width - width) / 2 : Theme.tilePadding
        y: tile.timed || tile.large && tile.media.active ? Theme.tilePadding : (tile.height - height) / 2
        width: tile.pictureSize
        height: width
        radius: Theme.radiusPicture
        source: tile.media.active ? tile.media.picture : ""
        before: tile.media.active ? tile.media.pictureBefore : ""
        blend: tile.media.pictureBlend
        glyph: "music"
        glyphColor: tile.media.active ? tile.media.accent : Theme.textFaint

        // Too small for buttons, so the picture is one. Else it brings the player to the front.
        MouseArea {
            anchors.fill: parent
            enabled: tile.pictureOnly ? tile.media.canPlayPause : tile.media.canRaise
            onClicked: tile.pictureOnly ? tile.media.playPause() : tile.media.raise()
        }
    }

    Column {
        visible: !tile.pictureOnly
        anchors.left: picture.right
        anchors.leftMargin: Theme.px(12)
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

        visible: !tile.pictureOnly && !tile.large && tile.media.active && tile.width >= Theme.px(250)
        anchors.right: parent.right
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: picture.verticalCenter
        small: true
        media: tile.media
    }

    SeekBar {
        id: progress

        visible: tile.timed
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: picture.bottom
        anchors.margins: Theme.tilePadding
        media: tile.media
    }

    MediaControls {
        id: below

        visible: tile.large && tile.media.active
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.px(8)
        media: tile.media
    }

    PlasmaLabel {
        visible: below.visible && tile.width >= Theme.px(280)
        anchors.left: parent.left
        anchors.leftMargin: Theme.tilePadding
        anchors.right: below.left
        anchors.rightMargin: Theme.px(6)
        anchors.verticalCenter: below.verticalCenter
        text: tile.media.identity || i18n("Media player")
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
        elide: Text.ElideRight
    }
}
