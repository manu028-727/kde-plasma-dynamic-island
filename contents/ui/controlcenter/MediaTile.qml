import QtQuick
import QtQuick.Layouts
import ".."
import "../activities"
import "../theme"

// What is playing, whatever else the pill shows.
Item {
    id: tile

    required property var media
    readonly property bool iconOnly: width < 100 || height < 62
    readonly property bool compact: width < 190 || height < 112
    readonly property real artSize: iconOnly ? Math.max(24, Math.min(width, height) - 18) : compact ? Math.max(36, Math.min(52, height - 22)) : Math.max(48, Math.min(64, height - 28))

    Accessible.role: Accessible.Grouping
    Accessible.name: media.active ? media.title + ". " + media.subtitle : i18n("No activity")

    RowLayout {
        visible: !tile.iconOnly
        anchors.fill: parent
        anchors.margins: tile.compact ? 10 : 14
        spacing: tile.compact ? 9 : 13

        Artwork {
            Layout.preferredWidth: tile.artSize
            Layout.preferredHeight: tile.artSize
            source: tile.media.active ? tile.media.artwork : ""
            cornerRadius: tile.compact ? Theme.radiusRow : Theme.radiusPicture
            glyphSize: tile.compact ? 28 : 36
            mode: tile.media.active ? "media" : "idle"
            playing: tile.media.playing
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    PlasmaLabel {
                        Layout.fillWidth: true
                        text: tile.media.active ? tile.media.title : i18n("Nothing playing")
                        color: Theme.text
                        font.pixelSize: tile.compact ? Theme.fontTitle : Theme.fontLarge
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }

                    PlasmaLabel {
                        Layout.fillWidth: true
                        text: tile.media.active ? tile.media.subtitle : ""
                        color: Theme.textMuted
                        font.pixelSize: tile.compact ? Theme.fontBody : Theme.fontLabel
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                }

                AudioBars {
                    visible: !tile.compact
                    Layout.preferredWidth: 36
                    Layout.preferredHeight: 28
                    barWidth: 4
                    spacing: 4
                    barColor: Theme.blue
                    playing: tile.media.playing
                }
            }

            ProgressBar {
                Layout.fillWidth: true
                Layout.preferredHeight: 6
                visible: !tile.compact && tile.media.active && tile.media.length > 0
                from: 0
                to: 1
                value: tile.media.progress
                accent: Theme.blue
            }

            RowLayout {
                visible: !tile.compact && tile.media.active
                Layout.fillWidth: true
                spacing: 8

                IslandButton {
                    iconName: "media-skip-backward"
                    compact: true
                    tooltipText: i18n("Previous")
                    enabled: tile.media.canGoPrevious
                    onClicked: tile.media.previous()
                }

                IslandButton {
                    iconName: tile.media.playing ? "media-playback-pause" : "media-playback-start"
                    compact: true
                    emphasized: true
                    tooltipText: tile.media.playing ? i18n("Pause") : i18n("Play")
                    enabled: tile.media.canPlayPause
                    onClicked: tile.media.playPause()
                }

                IslandButton {
                    iconName: "media-skip-forward"
                    compact: true
                    tooltipText: i18n("Next")
                    enabled: tile.media.canGoNext
                    onClicked: tile.media.next()
                }

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: tile.media.identity || i18n("Media player")
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontBody
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                }
            }
        }
    }

    Artwork {
        visible: tile.iconOnly
        anchors.centerIn: parent
        width: tile.artSize
        height: width
        source: tile.media.active ? tile.media.artwork : ""
        cornerRadius: Theme.radiusRow
        glyphSize: width * 0.7
        mode: tile.media.active ? "media" : "idle"
        playing: tile.media.playing
    }

    AudioBars {
        visible: tile.iconOnly && tile.media.playing && tile.width >= 58
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        height: 20
        barWidth: 4
        spacing: 2
        barColor: Theme.blue
        playing: visible
    }
}
