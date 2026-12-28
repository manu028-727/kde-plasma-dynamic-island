import QtQuick
import ".."

// The small round buttons in the corner of a tile.
Row {
    id: row

    // Each is { glyph, text, run } and may have enabled.
    property var actions: []

    spacing: 4

    Repeater {
        model: row.actions

        IslandButton {
            required property var modelData

            size: 28
            glyph: modelData.glyph
            tooltipText: modelData.text
            enabled: modelData.enabled ?? true
            onClicked: modelData.run()
        }
    }
}
