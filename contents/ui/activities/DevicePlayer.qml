import QtQuick
import ".."
import "../theme"

// What plays on a device of KDE Connect, in its view.
Rectangle {
    id: card

    // A Media.qml that is set to that device.
    required property var media

    radius: Theme.radiusPicture
    color: Theme.tileHover
    Accessible.role: Accessible.Grouping
    Accessible.name: media.title
    Accessible.description: media.subtitle

    Artwork {
        id: artwork

        x: Theme.px(8)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.px(40)
        height: width
        radius: Theme.px(8)
        source: card.media.picture
        before: card.media.pictureBefore
        blend: card.media.pictureBlend
        glyph: "music"
    }

    Column {
        anchors.left: artwork.right
        anchors.leftMargin: Theme.px(10)
        anchors.right: other.visible ? other.left : controls.left
        anchors.rightMargin: Theme.px(6)
        anchors.verticalCenter: parent.verticalCenter

        PlasmaLabel {
            width: parent.width
            text: card.media.title
            textFormat: Text.PlainText
            color: Theme.text
            font.pixelSize: Theme.fontBody
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: text.length > 0
            text: card.media.subtitle
            textFormat: Text.PlainText
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    IslandButton {
        id: other

        anchors.right: controls.left
        anchors.rightMargin: Theme.px(2)
        anchors.verticalCenter: parent.verticalCenter
        visible: card.media.other !== null
        glyph: "swap"
        bare: true
        size: Theme.px(28)
        tooltipText: i18n("Show %1", card.media.otherName)
        onClicked: card.media.switchPlayer()
    }

    MediaControls {
        id: controls

        anchors.right: parent.right
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: parent.verticalCenter
        media: card.media
        small: true
    }
}
