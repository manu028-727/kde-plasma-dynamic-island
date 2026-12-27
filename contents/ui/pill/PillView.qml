import QtQuick
import "../theme"

// The closed island: the black pill with the current activity inside.
Item {
    id: pillView

    required property var app
    // Whether the window around it is shown. Animations run on in a hidden window, so the
    // content is unloaded there.
    property bool live: true

    width: app.pillWidth
    height: app.pillHeight

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.island
        border.color: Theme.islandEdge
        border.width: 1
    }

    PillContent {
        app: pillView.app
        live: pillView.live
    }
}
