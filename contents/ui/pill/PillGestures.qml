import QtQuick
import "../island"

// Everything the pointer can do to the closed island:
//   click          open the current activity, or the control center when idle
//   double-click   control center
//   middle-click   play or pause
//   right-click    menu
//   scroll         volume
//   hold and drag  move the island
//   swipe          push a notification aside
SwipeArea {
    id: gestures

    required property var mover
    property bool locked: false

    signal menuRequested()

    // Set once a press has turned into a drag, so letting go is not also a click.
    property bool dragged: false
    readonly property int holdSlop: 6

    canSwipe: !dragged

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    cursorShape: mover.lifted ? Qt.ClosedHandCursor : Qt.ArrowCursor
    Accessible.role: Accessible.Button
    Accessible.name: i18n("Dynamic Island")
    Accessible.description: [app.activities.title, app.activities.subtitle, app.unreadText, app.cameraShown ? app.camera.description : "", app.microphoneShown ? app.microphone.description : ""].filter((text) => text.length > 0).join(". ")
    Accessible.onPressAction: app.island.toggleControlCenter()

    // Here, because the pill is always there. Needs Qt 6.8.
    Connections {
        function onSaid(text) {
            if (typeof gestures.Accessible.announce === "function")
                gestures.Accessible.announce(text);

        }

        target: gestures.app
    }


    onPressed: (mouse) => {
        dragged = false;
        if (mouse.button === Qt.RightButton) {
            menuRequested();
            return ;
        }
        if (mouse.button === Qt.LeftButton && !locked)
            holdTimer.restart();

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
        if (dragged || swiped)
            return ;

        if (mouse.button === Qt.MiddleButton)
            app.media.playPause();
        else if (mouse.button === Qt.LeftButton)
            app.island.click();
    }
    // Comes instead of the second click. The island knows how long ago the first one was.
    onDoubleClicked: (mouse) => {
        if (mouse.button === Qt.MiddleButton)
            app.media.playPause();
        else if (mouse.button === Qt.LeftButton)
            app.island.click();
    }
    onWheel: (wheel) => volumeWheel.scroll(wheel)

    // Of the system, not of the player: many players say they changed theirs and don't.
    VolumeWheel {
        id: volumeWheel

        onStep: (up, small) => gestures.app.audio.step(up, small)
    }

    Timer {
        id: holdTimer

        interval: 400
        onTriggered: {
            if (!gestures.pressed)
                return ;

            gestures.dragged = true;
            gestures.mover.lift(gestures.mapToGlobal(gestures.pressPoint.x, gestures.pressPoint.y));
        }
    }
}
