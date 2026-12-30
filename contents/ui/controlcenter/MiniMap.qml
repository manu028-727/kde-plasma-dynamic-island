import QtQuick
import "../theme"
import "LayoutMath.js" as LayoutMath

// A layout of the control center in small.
Item {
    id: map

    property var tiles: []
    property color color: Theme.textMuted
    readonly property var packed: LayoutMath.pack(tiles)
    readonly property real unit: Math.min(width / LayoutMath.COLUMNS, height / Math.max(1, packed.rows))
    readonly property real gap: Math.max(1, unit * 0.18)

    Repeater {
        model: Object.values(map.packed.tiles)

        Rectangle {
            required property var modelData

            x: (map.width - map.unit * LayoutMath.COLUMNS) / 2 + modelData.col * map.unit
            y: (map.height - map.unit * map.packed.rows) / 2 + modelData.row * map.unit
            width: modelData.w * map.unit - map.gap
            height: modelData.h * map.unit - map.gap
            radius: Math.min(width, height) * 0.22
            color: map.color
            antialiasing: true
        }
    }
}
