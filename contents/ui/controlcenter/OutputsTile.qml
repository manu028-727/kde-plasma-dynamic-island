import QtQuick
import ".."
import "../theme"

// Where the sound comes out. A click on one uses it.
ListTile {
    id: tile

    required property var app
    readonly property var audio: app.audio

    glyph: "headphones"
    title: i18n("Sound output")
    status: audio.nameOf(audio.output)
    active: audio.output !== null
    count: audio.outputs.length
    badge: 0
    rowHeight: Theme.px(35)
    emptyText: i18n("No output")
    actions: [
        {
            "glyph": "settings",
            "text": i18n("Audio settings"),
            "enabled": !app.layout.editing,
            "run": () => app.session.openSettings("audio")
        }
    ]
    onSymbolClicked: audio.nextOutput()
    Accessible.role: Accessible.Grouping
    Accessible.name: title
    Accessible.description: status

    Repeater {
        model: tile.pageOf(tile.audio.outputs)

        ChoiceRow {
            required property var modelData

            width: parent.width
            height: tile.rowHeight
            enabled: !tile.app.layout.editing
            exclusive: true
            chosen: modelData?.default ?? false
            title: tile.audio.nameOf(modelData)
            onClicked: tile.audio.useOutput(modelData)
        }
    }
}
