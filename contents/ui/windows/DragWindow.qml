import QtQuick
import org.kde.kirigami as Kirigami
import "../pill"
import "../placement"
import "../theme"

// The picked-up pill. It ignores the mouse and follows the pointer during a drag, while the
// window that was pressed stays still underneath (see PillWindow).
FloatingWindow {
    id: dragWindow

    required property var app
    required property IslandMover mover
    // Room for the slightly enlarged pill.
    readonly property int padding: 10
    // And for the bubble, on either side: it may have to change over at the edge of the screen.
    readonly property bool hasBubble: app.island.bubbleKey !== "" && app.island.bubble.out
    readonly property int room: hasBubble ? app.island.bubbleSize + Theme.bubbleGap : 0
    // Whether the copy is on screen, so the original can be hidden without a gap.
    property bool onScreen: false

    wanted: mover.lifted
    takesInput: false
    targetX: Math.round(mover.dragX) - padding - room
    targetY: Math.round(mover.dragY) - padding
    onVisibleChanged: {
        onScreen = false;
        if (visible)
            requestDrawn();

    }
    onDrawn: onScreen = true

    component Highlight: Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: "transparent"
        border.color: Theme.sea
        border.width: 1.5
        opacity: dragWindow.mover.phase === "dragging" ? 0.9 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Kirigami.Units.shortDuration
            }
        }
    }

    mainItem: Item {
        width: view.width + 2 * (dragWindow.padding + dragWindow.room)
        height: view.height + 2 * dragWindow.padding
        opacity: dragWindow.settled ? 1 : 0

        BubbleView {
            readonly property string side: dragWindow.mover.dragSide || dragWindow.app.island.bubbleSide

            visible: dragWindow.hasBubble
            app: dragWindow.app
            live: dragWindow.visible
            x: side === "left" ? dragWindow.padding : parent.width - dragWindow.padding - width
            anchors.verticalCenter: parent.verticalCenter
            scale: view.scale

            Highlight {
            }

            Behavior on x {
                enabled: dragWindow.onScreen

                NumberAnimation {
                    duration: Kirigami.Units.shortDuration
                    easing.type: Easing.InOutCubic
                }
            }
        }

        PillView {
            id: view

            anchors.centerIn: parent
            app: dragWindow.app
            live: dragWindow.visible
            scale: dragWindow.onScreen && dragWindow.mover.phase === "dragging" ? 1.07 : 1

            Behavior on scale {
                NumberAnimation {
                    duration: Kirigami.Units.shortDuration
                    easing.type: Easing.OutCubic
                }
            }

            Highlight {
            }
        }
    }
}
