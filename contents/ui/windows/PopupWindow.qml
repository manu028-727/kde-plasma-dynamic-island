import QtQuick
import "../controlcenter"
import "../island"
import "../placement"
import "../placement/IslandPlacement.js" as Placement

// The window of the open island. Its size is fixed per page and the shape morphs inside it,
// because resizing a window during an animation flickers.
FloatingWindow {
    id: popupWindow

    required property var app
    required property IslandMover mover
    readonly property IslandState island: app.island
    readonly property bool editing: island.page === "control" && app.layout.editing
    readonly property size pageSize: island.page !== "control" ? Qt.size(294, 104) : editing ? Qt.size(620, 570) : Qt.size(430, 540)
    readonly property var place: mover.current ? Placement.popup({
        "x": mover.rest.x,
        "y": mover.rest.y,
        "width": app.pillWidth,
        "height": app.pillHeight
    }, pageSize.width, pageSize.height, mover.current.screen) : { "x": 0, "y": 0, "pillX": 0, "pillY": 0 }

    wanted: island.mapped
    wantsFocus: island.takesFocus
    targetX: place.x
    targetY: place.y
    onDrawn: island.popupDrawn()
    onActiveChanged: {
        const leftIt = island.focused && !active;
        island.focused = active;
        if (leftIt && island.open && !island.menuOpen)
            island.close();

    }

    mainItem: Item {
        id: host

        width: popupWindow.pageSize.width
        height: popupWindow.pageSize.height
        opacity: popupWindow.settled ? 1 : 0
        Component.onCompleted: popupWindow.app.tileDrag.host = host

        Loader {
            anchors.fill: parent
            // A Loader is a focus scope: without this, Esc never reaches the page inside.
            focus: true
            active: popupWindow.island.mapped

            sourceComponent: OpenIsland {
                app: popupWindow.app
                pillX: popupWindow.place.pillX
                pillY: popupWindow.place.pillY
            }
        }

        DragGhost {
            drag: popupWindow.app.tileDrag
        }
    }
}
