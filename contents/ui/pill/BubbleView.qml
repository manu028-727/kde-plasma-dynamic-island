import QtQuick
import ".."
import "../theme"

// The bubble next to the pill: what a ring can show. When something else takes its place, the
// old one fades into the new one.
Rectangle {
    id: bubble

    required property var app
    property bool live: true
    // Off while SplitShape.qml draws the outline.
    property bool filled: true
    property real contentOpacity: 1
    readonly property string key: app.island.bubbleKey
    property var keys: [key, ""]
    property int current: 0

    width: app.island.bubbleSize
    height: width
    radius: width / 2
    color: filled ? Theme.island : "transparent"
    border.color: Theme.islandEdge
    border.width: filled ? 1 : 0

    onKeyChanged: {
        const next = 1 - current;
        keys = next === 0 ? [key, keys[1]] : [keys[0], key];
        current = next;
    }

    Repeater {
        model: 2

        Fader {
            id: slot

            required property int index
            readonly property var provider: bubble.app.activities.providerByKey(bubble.keys[index])

            anchors.fill: parent
            anchors.margins: Theme.bubbleInset
            shown: bubble.current === index
            opacity: Math.max(faint, presence * bubble.contentOpacity)

            Loader {
                anchors.fill: parent
                active: bubble.live && slot.visible
                sourceComponent: slot.provider?.bubbleComponent ?? null
            }
        }
    }
}
