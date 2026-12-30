import QtQuick
import QtQuick.Controls as QQC2
import ".."
import "../TextUtils.js" as TextUtils
import "../theme"

// The picture of what is playing. A click brings the player to the front.
Artwork {
    id: cover

    required property var media

    radius: Theme.radiusPicture
    source: media.picture
    before: media.pictureBefore
    blend: media.pictureBlend
    glyph: "music"
    glyphColor: media.accent

    MouseArea {
        id: area

        anchors.fill: parent
        visible: cover.media.canRaise
        hoverEnabled: true
        activeFocusOnTab: visible
        Accessible.role: Accessible.Button
        Accessible.name: i18n("Open %1", cover.media.identity || i18n("Media player"))
        Accessible.onPressAction: cover.media.raise()
        Keys.onSpacePressed: cover.media.raise()
        Keys.onReturnPressed: cover.media.raise()
        Keys.onEnterPressed: cover.media.raise()
        onClicked: cover.media.raise()
        QQC2.ToolTip.visible: containsMouse || activeFocus
        QQC2.ToolTip.text: TextUtils.literal(Accessible.name)
        QQC2.ToolTip.delay: 500

        Rectangle {
            anchors.fill: parent
            radius: cover.radius
            color: area.pressed ? Qt.alpha(Theme.ink, 0.45) : area.containsMouse ? Qt.alpha(Theme.ink, 0.25) : "transparent"
            border.color: Theme.accent
            border.width: area.activeFocus && !area.containsMouse ? 2 : 0
        }
    }
}
