import QtQuick
import "../theme"

// The pill and the bubble change places. Where that puts everything is in Trade.js.
QtObject {
    id: motion

    // What goes into the pill, and what into the bubble.
    property string toPill: ""
    property string toBubble: ""
    // The two pictures are on their own, instead of in the pill and in the bubble. That begins
    // before they move: the window that shows it has to be there first.
    property bool active: false
    property bool moving: false
    // In milliseconds.
    property real time: 0
    readonly property real progress: Math.min(1, time / Math.max(1, Theme.tradeDuration))
    // How much of them can be seen. The rest is what the pill and the bubble show themselves.
    property real presence: 1
    readonly property real share: active ? presence : 0
    // The text of what goes into the pill comes once the two have passed each other. Said here,
    // because the island may go on in another window meanwhile.
    readonly property real arrival: {
        const done = Math.max(0, Math.min(1, (progress - 0.5) / 0.32));
        return done * done * (3 - 2 * done);
    }

    signal settled()

    function prepare(pill, bubble) {
        fading.stop();
        toPill = pill;
        toBubble = bubble;
        time = 0;
        presence = 1;
        active = true;
    }

    function start() {
        if (active && !fading.running)
            moving = true;

    }

    // At once.
    function cancel() {
        fading.stop();
        moving = false;
        active = false;
    }

    // Something else happens now. The two fade where they are.
    function leave() {
        if (!moving) {
            if (!fading.running)
                cancel();

            return ;
        }
        moving = false;
        fading.restart();
    }

    // By this many milliseconds, see Beat.qml.
    function step(ms) {
        if (!moving)
            return ;

        time += ms;
        if (progress < 1)
            return ;

        cancel();
        settled();
    }

    readonly property NumberAnimation fading: NumberAnimation {
        target: motion
        property: "presence"
        to: 0
        duration: Theme.fadeOutDuration
        onFinished: {
            motion.active = false;
            motion.settled();
        }
    }
}
