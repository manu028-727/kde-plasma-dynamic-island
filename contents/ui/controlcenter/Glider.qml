import QtQuick
import "../theme"

// A position or a length that glides to where it belongs, or is exactly where the pointer has it.
// When it is let go, it glides on from there.
QtObject {
    id: glider

    // Where it belongs.
    property real rest: 0
    // Where the pointer has it, or NaN if it isn't held.
    property real held: NaN
    // Off for what has just been made, or isn't seen: that is in its place at once.
    property bool glides: false
    property real value: rest

    onRestChanged: settle()
    onHeldChanged: {
        if (isNaN(held)) {
            settle();
            return ;
        }
        way.stop();
        value = held;
    }

    function settle() {
        // On its way there already.
        if (!isNaN(held) || way.running && way.to === rest)
            return ;

        if (!glides || !Theme.animated) {
            way.stop();
            value = rest;
        } else if (value !== rest) {
            way.to = rest;
            way.restart();
        }
    }

    readonly property NumberAnimation way: NumberAnimation {
        target: glider
        property: "value"
        duration: Theme.slideDuration
        easing.type: Easing.OutCubic
    }
}
