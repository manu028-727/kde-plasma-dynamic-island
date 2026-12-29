import QtQuick
import "../theme"

// How far the bubble has come out of the island: from 0, inside, to 1, beside it.
QtObject {
    id: motion

    // Where it is, or is on its way to.
    property bool out: false
    property real apart: 0
    property bool moving: false

    signal settled()

    function jumpTo(isOut) {
        moving = false;
        animation.stop();
        out = isOut;
        apart = isOut ? 1 : 0;
    }

    function moveTo(isOut) {
        if (out === isOut)
            return ;

        if (!Theme.animated) {
            jumpTo(isOut);
            return ;
        }
        out = isOut;
        moving = true;
        animation.to = isOut ? 1 : 0;
        animation.restart();
    }

    property NumberAnimation animation: NumberAnimation {
        target: motion
        property: "apart"
        duration: Theme.splitDuration
        easing.type: motion.out ? Easing.OutCubic : Easing.InOutCubic
        onFinished: {
            motion.moving = false;
            motion.settled();
        }
    }
}
