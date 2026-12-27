import QtQuick
import QtQuick.Layouts
import ".."
import "../theme"

Item {
    id: musicPage

    required property var media

    RowLayout {
        anchors.fill: parent
        spacing: 10

        Artwork {
            Layout.preferredWidth: 58
            Layout.preferredHeight: 58
            Layout.alignment: Qt.AlignVCenter
            source: musicPage.media.artwork
            cornerRadius: Theme.radiusPicture
            bordered: true
            playing: musicPage.media.playing
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            PlasmaLabel {
                Layout.fillWidth: true
                text: musicPage.media.title
                color: Theme.text
                font.pixelSize: Theme.fontHeading
                font.weight: Font.Bold
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 5

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: musicPage.media.subtitle
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                AudioBars {
                    Layout.preferredWidth: 27
                    Layout.preferredHeight: 12
                    playing: musicPage.media.playing
                    barWidth: 3
                }
            }

            ProgressBar {
                Layout.fillWidth: true
                Layout.preferredHeight: 5
                visible: musicPage.media.length > 0
                from: 0
                to: 1
                value: musicPage.media.progress
                accent: Theme.blue
            }

            PlasmaLabel {
                Layout.fillWidth: true
                visible: musicPage.media.length > 0
                text: musicPage.media.formatTime(musicPage.media.position) + " / " + musicPage.media.formatTime(musicPage.media.length)
                color: Theme.textFaint
                font.pixelSize: Theme.fontTiny
                horizontalAlignment: Text.AlignRight
            }
        }

        RowLayout {
            spacing: 5

            IslandButton {
                iconName: "media-skip-backward"
                compact: true
                tooltipText: i18n("Previous")
                enabled: musicPage.media.canGoPrevious
                onClicked: musicPage.media.previous()
            }

            IslandButton {
                iconName: musicPage.media.playing ? "media-playback-pause" : "media-playback-start"
                compact: true
                emphasized: true
                tooltipText: musicPage.media.playing ? i18n("Pause") : i18n("Play")
                enabled: musicPage.media.canPlayPause
                onClicked: musicPage.media.playPause()
            }

            IslandButton {
                iconName: "media-skip-forward"
                compact: true
                tooltipText: i18n("Next")
                enabled: musicPage.media.canGoNext
                onClicked: musicPage.media.next()
            }
        }
    }
}
