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
        // The buttons stay when something about them changes, and with them the keyboard.
        model: row.actions.length

        IslandButton {
            required property int index
            readonly property var action: row.actions[index] ?? null

            size: Theme.px(28)
            glyph: action?.glyph ?? ""
            tooltipText: action?.text ?? ""
            enabled: action?.enabled ?? true
            onClicked: action.run()
        }
    }
}
