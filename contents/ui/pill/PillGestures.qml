import QtQuick

// Everything the pointer can do to the closed island:
//   click          open the current activity, or the control center when idle
//   double-click   control center
//   middle-click   play or pause
//   right-click    menu
//   scroll         volume
//   hold and drag  move the island
MouseArea {
    id: gestures

    required property var app
    required property var mover
    property bool locked: false

    signal menuRequested()

    property point pressPoint: Qt.point(0, 0)
    // Set once a press has turned into a drag, so letting go is not also a click.
    property bool dragged: false
    readonly property int holdSlop: 6

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    cursorShape: mover.lifted ? Qt.ClosedHandCursor : Qt.ArrowCursor
    Accessible.role: Accessible.Button
    Accessible.name: i18n("Dynamic Island")
    Accessible.description: app.activities.title + ". " + app.activities.subtitle
    Accessible.onPressAction: app.island.toggleControlCenter()

    onPressed: (mouse) => {
        dragged = false;
        if (mouse.button === Qt.RightButton) {
            menuRequested();
            return ;
        }
        if (mouse.button === Qt.LeftButton && !locked) {
            pressPoint = Qt.point(mouse.x, mouse.y);
            holdTimer.restart();
        }
    }
    onPositionChanged: (mouse) => {
        // No button held means the release never arrived; the drag ends here.
        if (mover.phase === "dragging" && !(mouse.buttons & Qt.LeftButton))
            mover.drop();
        else if (mover.phase === "dragging")
            mover.dragTo(mapToGlobal(mouse.x, mouse.y));
        else if (holdTimer.running && Math.hypot(mouse.x - pressPoint.x, mouse.y - pressPoint.y) > holdSlop)
            holdTimer.stop();
    }
    onReleased: (mouse) => {
        holdTimer.stop();
        if (mover.phase === "dragging") {
            mover.dragTo(mapToGlobal(mouse.x, mouse.y));
            mover.drop();
        }
    }
    onCanceled: {
        holdTimer.stop();
        mover.cancel();
    }
    onClicked: (mouse) => {
        if (dragged)
            return ;

        if (mouse.button === Qt.MiddleButton)
            app.media.playPause();
        else if (mouse.button === Qt.LeftButton)
            clickTimer.restart();
    }
    onDoubleClicked: (mouse) => {
        if (mouse.button === Qt.MiddleButton) {
            app.media.playPause();
        } else if (mouse.button === Qt.LeftButton) {
            holdTimer.stop();
            clickTimer.stop();
            app.island.toggleControlCenter();
        }
    }
    onWheel: (wheel) => {
        // Of the player if there is one, else of the system.
        if (app.media.active)
            app.media.stepVolume(wheel.angleDelta.y > 0);
        else
            app.audio.step(wheel.angleDelta.y > 0);
    }

    Timer {
        id: holdTimer

        interval: 400
        onTriggered: {
            if (!gestures.pressed)
                return ;

            gestures.dragged = true;
            clickTimer.stop();
            gestures.mover.lift(gestures.mapToGlobal(gestures.pressPoint.x, gestures.pressPoint.y));
        }
    }

    // Waits to see whether a second click follows.
    Timer {
        id: clickTimer

        interval: 210
        onTriggered: gestures.app.island.pillClicked()
    }
}
