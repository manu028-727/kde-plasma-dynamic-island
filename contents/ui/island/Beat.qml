import QtQuick

// The beat that the island moves to: one step for each frame that its window draws.
//
// Qt's own animations follow the screen only while there is a single window. In Plasma there are
// many, and then they run on a timer that is a little faster than the screen. Every half second
// or so, one frame then has two steps in it, and that is seen as a skip.
QtObject {
    id: beat

    property bool running: false
    // From one frame to the next, in milliseconds. Learned from the frames.
    property real pace: 16.7
    property double last: 0
    property double started: 0

    // How many in a row didn't fit that at all.
    property int strange: 0
    // The one before was part of a movement as well. Only then one frame directly follows the
    // other. At rest they come whenever there is something to draw.
    property bool followed: false

    signal step(real ms)

    // Frames come a little early or late, and only the average counts. A single one that is much
    // too late means nothing. Several do: then this is another screen, or a computer that can't
    // draw more of them.
    function learn(passed) {
        if (passed < 3 || passed > 200)
            return ;

        if (passed > 1.7 * pace || passed < 0.6 * pace) {
            if (++strange > 1)
                pace += (passed - pace) * 0.6;

            return ;
        }
        strange = 0;
        pace += (passed - pace) * 0.15;
    }

    onRunningChanged: started = Date.now()

    function frame() {
        const now = Date.now();
        const passed = now - last;
        last = now;
        if (running && followed)
            learn(passed);

        followed = running;
        // Also after a late one: a slightly longer way is seen less than a larger step.
        if (running)
            step(pace);

    }

    // In case the window doesn't draw, for example because the screen is off.
    property FrameAnimation spare: FrameAnimation {
        running: beat.running
        onTriggered: {
            if (Date.now() - Math.max(beat.last, beat.started) > 100)
                beat.step(Math.min(frameTime * 1000, 34));

        }
    }
}
