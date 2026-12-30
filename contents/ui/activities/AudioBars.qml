import QtQuick
import "../theme"

// Four bars that dance while music plays and rest while it is paused. The clock sets the beat:
// when the island goes on in another window, the bars there are just as high.
Item {
    id: bars

    property bool playing: false
    property color color: Theme.accent
    readonly property real barWidth: Math.max(2, Math.round(width / 7))

    // From 0, at rest, to 1.
    property real liveliness: playing ? 1 : 0
    readonly property bool dancing: Theme.animated && liveliness > 0

    Behavior on liveliness {
        NumberAnimation {
            duration: Theme.slideDuration
        }
    }

    opacity: 0.55 + 0.45 * liveliness

    Repeater {
        model: [
            { "low": 0.3, "high": 0.75, "ms": 430 },
            { "low": 0.45, "high": 1, "ms": 350 },
            { "low": 0.25, "high": 0.85, "ms": 390 },
            { "low": 0.35, "high": 0.65, "ms": 310 }
        ]

        Rectangle {
            id: bar

            required property var modelData
            required property int index
            // Up and down once is 1.
            property real beat: 0
            property real start: 0
            readonly property real level: modelData.low + bars.liveliness * (modelData.high - modelData.low) * (1 - Math.cos(2 * Math.PI * beat)) / 2
            readonly property bool dancing: bars.dancing

            function dance() {
                if (!dancing) {
                    animation.stop();
                    return ;
                }
                start = Date.now() % animation.duration / animation.duration;
                animation.restart();
            }

            onDancingChanged: dance()
            Component.onCompleted: dance()

            x: index * (bars.width - width) / 3
            anchors.verticalCenter: parent.verticalCenter
            width: bars.barWidth
            height: Math.max(width, bars.height * level)
            radius: width / 2
            color: bars.color

            NumberAnimation {
                id: animation

                target: bar
                property: "beat"
                loops: Animation.Infinite
                from: bar.start
                to: bar.start + 1
                duration: 2 * bar.modelData.ms
            }
        }
    }
}
