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
    status: count === 0 ? "" : i18np("%1 app plays", "%1 apps play", count)
    active: count > 0
    count: audio.streams.length
    rowHeight: Theme.px(35)
    emptyText: i18n("Nothing playing")
    onSymbolClicked: app.session.openSettings("audio")

    Repeater {
        model: tile.pageOf(tile.audio.streams)

        Rectangle {
            id: row

            required property var modelData
            readonly property bool muted: modelData?.muted ?? false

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
                source: tile.audio.iconOf(row.modelData)
                fallback: "audio-volume-high"
                color: Theme.text
                roundToIconSize: false
                opacity: row.muted ? 0.4 : 1
            }

            PlasmaLabel {
                anchors.left: slider.left
                anchors.right: slider.right
                anchors.bottom: slider.top
                text: tile.audio.appOf(row.modelData)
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
                name: tile.audio.appOf(row.modelData)
                value: tile.audio.percentOf(row.modelData)
                dimmed: row.muted
                onMoved: (value) => tile.audio.setPercentOf(row.modelData, value)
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
                onClicked: row.modelData.muted = !row.muted
            }
        }
    }
}
