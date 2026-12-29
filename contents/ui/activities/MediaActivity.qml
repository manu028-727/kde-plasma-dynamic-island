import QtQuick
import ".."
import "../theme"

ActivityProvider {
    id: provider

    required property var app
    readonly property var media: app.media

    key: "media"
    active: app.settings.mediaActivityEnabled && media.active
    priority: 100
    lasts: true
    title: media.title
    subtitle: media.subtitle
    accent: media.accent
    autoCloseMs: app.settings.ongoingPopupMs
    visualComponent: Component {
        Ring {
            value: provider.media.length > 0 ? provider.media.progress : -1
            color: provider.media.accent

            Artwork {
                anchors.fill: parent
                anchors.margins: parent.value >= 0 ? 3.5 * Theme.size : 0
                source: provider.media.picture
                before: provider.media.pictureBefore
                blend: provider.media.pictureBlend
                glyph: "music"
                glyphColor: provider.media.accent
            }
        }
    }
    trailingWidth: Theme.px(16)
    trailingComponent: Component {
        Item {
            AudioBars {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: Theme.px(14)
                playing: provider.media.playing
                color: provider.media.accent
            }
        }
    }
    function pause() {
        media.playPause();
    }

    expandedSize: Qt.size(Theme.px(360), Theme.px(media.length > 0 ? 158 : 146))
    expandedComponent: Component {
        MusicExpanded {
            media: provider.media
            levels: provider.app.levels
        }
    }
}
