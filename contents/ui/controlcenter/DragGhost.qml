import QtQuick
import org.kde.kirigami as Kirigami
import "../theme"
import "ModuleRegistry.js" as ModuleRegistry

// What follows the mouse while a tile is dragged.
Rectangle {
    id: ghost

    required property TileDrag drag

    width: drag.size
    height: drag.size
    x: drag.x - width / 2
    y: drag.y - height / 2
    visible: opacity > 0
    opacity: drag.active ? 0.92 : 0
    radius: Theme.radiusPicture
    color: Theme.tilePressed
    border.color: Theme.focus
    border.width: 1
    z: 1000

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.quickDuration
        }
    }

    Kirigami.Icon {
        // Kept while the ghost fades out.
        property string shown: ""
        readonly property string wanted: ghost.drag.source ? ModuleRegistry.info(ghost.drag.source.moduleId).icon : ""

        onWantedChanged: {
            if (wanted.length > 0)
                shown = wanted;

        }
        anchors.centerIn: parent
        width: Math.min(30, parent.width - 18)
        height: width
        source: shown
        color: Theme.text
    }
}
