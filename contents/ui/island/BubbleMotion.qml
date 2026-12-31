import QtQuick
import "../theme"
import "Spring.js" as Spring

// How far the bubble has come out of the island: from 0, inside, to 1, beside it. On its way
// out it goes a little further and comes back, like a drop that has let go.
QtObject {
    id: motion

    // Where it is, or is on its way to.
    property bool out: false
    property real apart: 0
    property bool moving: false

    property real from: 0
    // In milliseconds. Below 0 it still waits.
    property real time: 0
    readonly property int duration: out ? Theme.splitDuration : Theme.mergeDuration

    signal settled()

    function jumpTo(isOut) {
        moving = false;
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
        out = isOut;
        from = apart;
        time = isOut ? -(wait ?? 0) : 0;
        moving = true;
    }

    // Out from where it is, after something else has moved it.
    function goOn() {
        if (!out || apart === 1)
            return ;

        if (!Theme.animated) {
            jumpTo(true);
            return ;
        }
        from = apart;
        time = 0;
        moving = true;
    }

    // By this many milliseconds, see Beat.qml.
    function step(ms) {
        if (!moving)
            return ;

        time += ms;
        if (time >= duration) {
            apart = out ? 1 : 0;
            moving = false;
            settled();
            return ;
        }
        if (time <= 0)
            return ;

        const done = time / duration;
        // Out: slowly while the neck gets thinner, then a little past its place.
        apart = out ? from + (1 - from) * Spring.curve(done, 0.42, 0.05, 0.38, 1.1) : from * (1 - Spring.curve(done, 0.45, 0.03, 0.55, 0.97));
    }
}
