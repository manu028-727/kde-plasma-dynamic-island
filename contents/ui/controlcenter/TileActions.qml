import QtQuick
import ".."
import "../theme"

// The small round buttons in the corner of a tile.
Row {
    id: row

    // Each is { glyph, text, run } and may have enabled.
    property var actions: []

    spacing: Theme.px(4)

    Repeater {
        model: row.actions

        IslandButton {
            required property var modelData

            size: Theme.px(28)
            glyph: modelData.glyph
            tooltipText: modelData.text
            enabled: modelData.enabled ?? true
            onClicked: modelData.run()
        }
    }
}
