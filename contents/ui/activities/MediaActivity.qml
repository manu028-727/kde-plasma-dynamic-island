import QtQuick
import ".."

ActivityProvider {
    id: provider

    required property var app
    readonly property var media: app.media

    key: "media"
    active: app.settings.mediaActivityEnabled && media.active
    priority: 100
    title: media.title
    subtitle: media.subtitle
    autoCloseMs: app.settings.ongoingPopupMs
    visualComponent: Component {
        Artwork {
            source: provider.media.artwork
            mode: "media"
            playing: provider.media.playing
        }
    }
    compactComponent: Component {
        MusicCompact {
            media: provider.media
        }
    }
    expandedComponent: Component {
        MusicExpanded {
            media: provider.media
        }
    }
}
