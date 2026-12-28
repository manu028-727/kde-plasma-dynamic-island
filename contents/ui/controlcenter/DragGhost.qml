import QtQuick
import ".."
import "../theme"
import "ModuleRegistry.js" as ModuleRegistry

// What follows the mouse while a tile is dragged.
Rectangle {
    id: ghost

    required property TileDrag drag
    // Kept while the ghost fades out.
    property string shown: ""
    readonly property string wanted: drag.source ? ModuleRegistry.info(drag.source.moduleId).glyph : ""

    onWantedChanged: {
        if (wanted.length > 0)
            shown = wanted;

    }
    width: drag.size
    height: drag.size
    x: drag.x - width / 2
    y: drag.y - height / 2
    visible: opacity > 0
    opacity: drag.active ? 1 : 0
    radius: Theme.radiusPicture + Theme.px(2)
    color: Theme.raisedHover

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.quickDuration
        }
    }

    Glyph {
        anchors.centerIn: parent
        name: ghost.shown
        size: Theme.px(24)
    }
}
