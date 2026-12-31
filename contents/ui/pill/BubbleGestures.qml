import QtQuick

// Everything the pointer can do to the bubble:
//   click          open what is in it
//   middle-click   pause it, or go on
//   right-click    menu
//   scroll         volume
//   hold and drag  move the island
//   swipe          put it away until it has something new
// With a finger, holding it and letting go without having moved it opens the menu.
MouseArea {
    id: gestures

    required property var app
    required property var mover
    property bool locked: false
    readonly property var provider: app.activities.providerByKey(app.island.bubbleKey)
    readonly property int slop: 8
    // A swipe has to go this far.
    readonly property int enough: 28

    signal menuRequested()

    property point pressPoint: Qt.point(0, 0)
    // Letting go of a drag or a swipe is not a click.
    property bool handled: false
    property bool byFinger: false
    // A finger holds it and has not moved it.
    property bool held: false

    hoverEnabled: true
    preventStealing: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    cursorShape: mover.lifted ? Qt.ClosedHandCursor : Qt.ArrowCursor
    Accessible.role: Accessible.Button
    Accessible.name: provider?.title ?? ""
    Accessible.description: provider?.subtitle ?? ""
    Accessible.onPressAction: app.island.clickBubble()

    onPressed: (mouse) => {
        handled = false;
        held = false;
        byFinger = mouse.source !== Qt.MouseEventNotSynthesized;
        pressPoint = Qt.point(mouse.x, mouse.y);
        if (mouse.button === Qt.RightButton)
            menuRequested();
        else if (mouse.button === Qt.LeftButton && (byFinger || !locked && !app.island.open))
            holdTimer.restart();
    }
    onPositionChanged: (mouse) => {
        if (Math.hypot(mouse.x - pressPoint.x, mouse.y - pressPoint.y) > slop)
            held = false;

        if (mover.phase === "dragging") {
            // No button held means the release never arrived; the drag ends here.
            if (mouse.buttons & Qt.LeftButton)
                mover.dragTo(mapToGlobal(mouse.x, mouse.y));
            else
                mover.drop();
            return ;
        }
        if (!(mouse.buttons & Qt.LeftButton) || handled)
            return ;

        const dx = mouse.x - pressPoint.x;
        const dy = mouse.y - pressPoint.y;
        if (Math.hypot(dx, dy) > slop)
            holdTimer.stop();

        if (Math.abs(dx) > enough && Math.abs(dx) > 1.5 * Math.abs(dy)) {
            handled = true;
            app.island.pushBubbleAway();
        }
    }
    onReleased: (mouse) => {
        holdTimer.stop();
        if (held) {
            mover.cancel();
            menuRequested();
        } else if (mover.phase === "dragging") {
            mover.dragTo(mapToGlobal(mouse.x, mouse.y));
            mover.drop();
        } else if (Math.hypot(mouse.x - pressPoint.x, mouse.y - pressPoint.y) > slop) {
            handled = true;
        }
    }
    onCanceled: {
        held = false;
        holdTimer.stop();
        mover.cancel();
    }
    onClicked: (mouse) => {
        if (handled)
            return ;

        if (mouse.button === Qt.MiddleButton)
            provider?.pause();
        else if (mouse.button === Qt.LeftButton)
            app.island.clickBubble();
    }
    onWheel: (wheel) => volumeWheel.scroll(wheel)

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

            gestures.handled = true;
            gestures.held = gestures.byFinger;
            if (gestures.locked || gestures.app.island.open)
                return ;

            gestures.mover.lift(gestures.mapToGlobal(gestures.pressPoint.x, gestures.pressPoint.y));
        }
    }
}
