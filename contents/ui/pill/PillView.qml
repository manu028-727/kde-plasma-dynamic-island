import QtQuick
import "../theme"

// The closed island.
Rectangle {
    id: pillView

    required property var app
    // Whether the window around it is shown. Animations run on in a hidden window, so the
    // content is unloaded there.
    property bool live: true

    width: app.island.pillWidth
    height: Theme.pillHeight
    radius: height / 2
    color: Theme.island
    border.color: Theme.islandEdge
    border.width: 1
    clip: true

    PillFace {
        anchors.fill: parent
        app: pillView.app
        live: pillView.live
    }
}
