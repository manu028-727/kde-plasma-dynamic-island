import QtQuick
import org.kde.kirigami as Kirigami
import "../pill"

// The picked-up pill. It ignores the mouse and follows the pointer during a drag, while the
// window that was pressed stays still underneath (see PillWindow).
FloatingWindow {
    id: dragWindow

    required property var app
    required property var controller
    required property var mover
    // Room for the slightly enlarged pill.
    readonly property int padding: 10
    // Whether the copy is on screen, so the original can be hidden without a gap.
    property bool onScreen: false

    wanted: mover.lifted
    takesInput: false
    targetX: Math.round(mover.dragX) - padding
    targetY: Math.round(mover.dragY) - padding
    onVisibleChanged: {
        onScreen = false;
        if (visible)
            requestDrawn();

    }
    onDrawn: onScreen = true

    mainItem: Item {
        width: view.width + 2 * dragWindow.padding
        height: view.height + 2 * dragWindow.padding
        opacity: dragWindow.settled ? 1 : 0

        PillView {
            id: view

            anchors.centerIn: parent
            app: dragWindow.app
            controller: dragWindow.controller
            live: dragWindow.visible
            scale: dragWindow.onScreen && dragWindow.mover.phase === "dragging" ? 1.07 : 1

            Behavior on scale {
                NumberAnimation {
                    duration: Kirigami.Units.shortDuration
                    easing.type: Easing.OutCubic
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: "transparent"
                border.color: "#8e8eff"
                border.width: 1
                opacity: dragWindow.mover.phase === "dragging" ? 0.75 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: Kirigami.Units.shortDuration
                    }
                }
            }
        }
    }
}
