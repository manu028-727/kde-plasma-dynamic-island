import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

// The volume of every application that plays something.
ListTile {
    id: tile

    readonly property var audio: app.audio

    glyph: "mixer"
    title: i18n("App volumes")
    titleShort: i18nc("short for App volumes", "Apps")
    status: count === 0 ? "" : i18np("%1 app plays", "%1 apps play", count)
    active: count > 0
    count: audio.streams.length
    onSmallClicked: openList()
    repeater: rows
    ids: audio.streams.map((stream) => String(stream.index))
    rowHeight: Theme.rowHeight
    emptyText: i18n("Nothing playing")

    Repeater {
        id: rows

        readonly property var page: tile.pageOf(tile.audio.streams)

        // The rows stay when an application starts or stops to play, or the slider would be lost
        // while it is dragged.
        model: tile.motion.places

        Rectangle {
            id: row

            required property int index
            readonly property var stream: rows.page[index] ?? null
            readonly property bool muted: stream?.muted ?? false

            width: parent.width
            height: tile.rowHeight
            radius: Theme.radiusRow
            color: Theme.tileHover

            Kirigami.Icon {
                id: icon

                x: Theme.px(8)
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(22)
                height: width
                source: tile.audio.iconOf(row.stream)
                fallback: "audio-volume-high"
                color: Theme.text
                roundToIconSize: false
                opacity: row.muted ? 0.4 : 1
            }

            PlasmaLabel {
                anchors.left: slider.left
                anchors.right: slider.right
                anchors.bottom: slider.top
                text: tile.audio.appOf(row.stream)
                textFormat: Text.PlainText
                Accessible.ignored: true
                color: Theme.text
                font.pixelSize: Theme.fontBody
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            RowSlider {
                id: slider

                anchors.left: icon.right
                anchors.leftMargin: Theme.px(9)
                anchors.right: mute.left
                anchors.rightMargin: Theme.px(8)
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Theme.px(2)
                height: Theme.px(14)
                enabled: !tile.app.layout.editing
                name: tile.audio.appOf(row.stream)
                value: tile.audio.percentOf(row.stream)
                dimmed: row.muted
                onMoved: (value) => tile.audio.setPercentOf(row.stream, value)
            }

            IslandButton {
                id: mute

                anchors.right: parent.right
                anchors.rightMargin: Theme.px(6)
                anchors.verticalCenter: parent.verticalCenter
                bare: true
                size: Theme.px(30)
                enabled: !tile.app.layout.editing
                glyph: row.muted ? "speaker-off" : "speaker"
                tooltipText: row.muted ? i18n("Unmute") : i18n("Mute")
                Accessible.description: slider.name
                onClicked: row.stream.muted = !row.muted
            }
        }
    }
}
