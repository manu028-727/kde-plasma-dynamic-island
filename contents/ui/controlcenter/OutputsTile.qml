import QtQuick
import ".."
import "../theme"

// Where the sound comes out. A click on one uses it.
ListTile {
    id: tile

    readonly property var audio: app.audio

    glyph: "headphones"
    title: i18n("Sound output")
    titleShort: i18nc("short for Sound output", "Sound")
    status: audio.output || full ? audio.nameOf(audio.output) : i18n("No output")
    active: audio.output !== null
    count: audio.outputs.length
    badge: 0
    rowHeight: Theme.rowHeight
    emptyText: i18n("No output")
    actions: [
        {
            "glyph": "settings",
            "text": i18n("Audio settings"),
            "enabled": !app.layout.editing,
            "run": () => app.session.openSettings("audio")
        }
    ]
    // Between two, a click goes from one to the other.
    onSmallClicked: count === 2 ? audio.nextOutput() : openList()

    Repeater {
        model: tile.pageOf(tile.audio.outputs)

        ChoiceRow {
            required property var modelData

            width: parent.width
            height: tile.rowHeight
            enabled: !tile.app.layout.editing
            exclusive: true
            chosen: modelData?.default ?? false
            glyph: tile.audio.glyphOf(modelData)
            title: tile.audio.nameOf(modelData)
            onClicked: tile.audio.useOutput(modelData)
        }
    }
}
