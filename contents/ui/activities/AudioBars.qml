import QtQuick
import "../theme"

// Four bars that dance while music plays and rest while it is paused.
Item {
    id: bars

    property bool playing: false
    property color color: Theme.sea
    readonly property real barWidth: Math.max(2, Math.round(width / 7))

    opacity: playing ? 1 : 0.55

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
            property real level: modelData.low

            x: index * (bars.width - width) / 3
            anchors.verticalCenter: parent.verticalCenter
            width: bars.barWidth
            height: Math.max(width, bars.height * level)
            radius: width / 2
            color: bars.color

            SequentialAnimation on level {
                running: bars.playing && Theme.animated
                loops: Animation.Infinite

                NumberAnimation {
                    to: bar.modelData.high
                    duration: bar.modelData.ms
                    easing.type: Easing.InOutSine
                }

                NumberAnimation {
                    to: bar.modelData.low
                    duration: bar.modelData.ms
                    easing.type: Easing.InOutSine
                }
            }
        }
    }
}
