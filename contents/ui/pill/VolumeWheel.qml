import QtQuick

// Turns scrolling into steps of the volume. A wheel moves in notches, a touchpad in a stream of
// tiny movements, so what counts is how far it went and not how often it said so.
Item {
    id: volumeWheel

    // On a touchpad, this is ten pixels, or about a millimetre.
    readonly property int notch: 120
    // Less than a notch, kept for the next movement.
    property real rest: 0
    // Small steps still to do. Plasma loses some if they come all at once.
    property int waiting: 0

    // small: one percent, else as much as a volume key.
    signal step(bool up, bool small)

    function scroll(wheel) {
        // Fingers never move quite straight.
        if (Math.abs(wheel.angleDelta.x) > Math.abs(wheel.angleDelta.y))
            return ;

        rest += wheel.angleDelta.y;
        const notches = Math.trunc(rest / notch);
        rest -= notches * notch;
        // Only a touchpad has a beginning and an end, and something in between.
        if (wheel.phase === Qt.ScrollUpdate) {
            waiting += notches;
        } else {
            for (let i = 0; i < Math.abs(notches); ++i)
                step(notches > 0, false);
        }
    }

    Timer {
        interval: 10
        repeat: true
        triggeredOnStart: true
        running: volumeWheel.waiting !== 0
        onTriggered: {
            const up = volumeWheel.waiting > 0;
            volumeWheel.waiting -= up ? 1 : -1;
            volumeWheel.step(up, true);
        }
    }
}
