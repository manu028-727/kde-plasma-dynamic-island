import QtQuick
import "../theme"

// How far the bubble has come out of the island: from 0, inside, to 1, beside it. On its way
// out it goes a little further and comes back, like a drop that has let go.
QtObject {
    id: motion

    // Where it is, or is on its way to.
    property bool out: false
    property real apart: 0
    property bool moving: false

    signal settled()

    function jumpTo(isOut) {
        moving = false;
        leaving.stop();
        returning.stop();
        out = isOut;
        apart = isOut ? 1 : 0;
    }

    // wait is in milliseconds. While the island itself moves, nobody would see the bubble leave.
    function moveTo(isOut, wait) {
        if (out === isOut)
            return ;

        if (!Theme.animated) {
            jumpTo(isOut);
            return ;
        }
        leaving.stop();
        returning.stop();
        out = isOut;
        moving = true;
        if (isOut) {
            pause.duration = wait ?? 0;
            leaving.restart();
        } else {
            returning.restart();
        }
    }

    function arrive() {
        moving = false;
        settled();
    }

    property SequentialAnimation leaving: SequentialAnimation {
        PauseAnimation {
            id: pause
        }

        NumberAnimation {
            target: motion
            property: "apart"
            to: 1
            duration: Theme.splitDuration
            easing.type: Easing.BezierSpline
            // Slowly while the neck gets thinner, then a little past its place.
            easing.bezierCurve: [0.42, 0.05, 0.38, 1.1, 1, 1]
        }

        onFinished: motion.arrive()
    }

    property NumberAnimation returning: NumberAnimation {
        target: motion
        property: "apart"
        to: 0
        duration: Theme.mergeDuration
        easing.type: Easing.InOutQuad
        onFinished: motion.arrive()
    }
}
