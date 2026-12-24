import QtQuick
import org.kde.kirigami as Kirigami

// The window of the open island. Its size is fixed per page and the shape morphs inside it,
// because resizing a window during an animation flickers.
FloatingWindow {
    id: popupWindow

    required property var app
    property var place: ({ "x": 0, "y": 0 })
    property Component content: null
    readonly property alias host: dialogHost

    wanted: app.dialogVisible
    wantsFocus: app.popupAcceptsFocus
    targetX: place.x
    targetY: place.y
    onActiveChanged: {
        if (active) {
            app.dialogActive = true;
            return ;
        }
        const shouldClose = app.dialogActive && app.dialogVisible && app.islandOpen && !app.popupMenuOpen;
        app.dialogActive = false;
        if (shouldClose)
            app.closeIsland();
    }

    mainItem: Item {
        id: dialogHost

        width: popupWindow.app.popupWidth
        height: popupWindow.app.popupHeight
        opacity: popupWindow.settled ? 1 : 0

        Loader {
            anchors.fill: parent
            // A Loader is a focus scope: without this, Esc never reaches the page inside.
            focus: true
            active: popupWindow.app.dialogVisible
            sourceComponent: popupWindow.content
        }

        // The tile being dragged in the control center's edit mode.
        Rectangle {
            width: popupWindow.app.controlDragSize
            height: popupWindow.app.controlDragSize
            x: popupWindow.app.controlDragX
            y: popupWindow.app.controlDragY
            radius: 17
            visible: popupWindow.app.controlEditMode && (popupWindow.app.controlDragActive || opacity > 0)
            opacity: popupWindow.app.controlDragActive ? 0.92 : 0
            color: "#20212a"
            border.color: "#8e8eff"
            border.width: 1
            z: 1000

            Drag.active: popupWindow.app.controlDragActive
            Drag.source: popupWindow.app.controlDragSource
            Drag.hotSpot.x: width / 2
            Drag.hotSpot.y: height / 2

            Behavior on opacity {
                NumberAnimation { duration: 90 }
            }

            Kirigami.Icon {
                anchors.centerIn: parent
                width: Math.min(30, parent.width - 18)
                height: width
                source: popupWindow.app.controlDragIcon
                color: "#f8f8fb"
            }
        }
    }
}
