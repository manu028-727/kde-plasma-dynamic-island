import QtQuick
import "../theme"

// Where one row of a list is on its way, see RowMotion.qml.
Translate {
    id: slide

    required property Item row
    property var then: null

    function stop() {
        sliding.stop();
        fading.stop();
        leaving.stop();
        finish();
        x = 0;
        y = 0;
    }

    function from(distance) {
        y = distance;
        sliding.restart();
    }

    function appear() {
        row.opacity = 0;
        fading.restart();
    }

    function leave(what) {
        then = what;
        leaving.restart();
    }

    function finish() {
        const what = then;
        then = null;
        what?.();
    }

    // The control center was closed on the way.
    Component.onDestruction: finish()

    readonly property NumberAnimation sliding: NumberAnimation {
        target: slide
        property: "y"
        to: 0
        duration: Theme.slideDuration
        easing.type: Easing.OutCubic
    }
    // Once the others have made room.
    readonly property SequentialAnimation fading: SequentialAnimation {
        PauseAnimation {
            duration: 0.4 * Theme.slideDuration
        }

        NumberAnimation {
            target: slide.row
            property: "opacity"
            to: 1
            duration: Theme.fadeInDuration
        }
    }
    readonly property SequentialAnimation leaving: SequentialAnimation {
        ParallelAnimation {
            NumberAnimation {
                target: slide.row
                property: "opacity"
                to: 0
                duration: Theme.fadeOutDuration
            }

            NumberAnimation {
                target: slide
                property: "x"
                to: Theme.px(6)
                duration: Theme.fadeOutDuration
                easing.type: Easing.InQuad
            }
        }

        ScriptAction {
            script: slide.finish()
        }

        // It is taken out by whoever has the list, usually at once. If not, it is back.
        PauseAnimation {
            duration: 1500
        }

        ScriptAction {
            script: slide.x = 0
        }

        NumberAnimation {
            target: slide.row
            property: "opacity"
            to: 1
            duration: Theme.fadeInDuration
        }
    }
}
