import QtQuick
import ".."
import "../island"
import "../theme"

// The two round pictures while the pill and the bubble change places. One runs through the pill
// to its other end, and the other one passes behind it on its way out. As large as the pill.
Item {
    id: pictures

    required property var app
    readonly property IslandState island: app.island
    readonly property TradeMotion trade: island.trade
    readonly property var places: island.placesAt(trade.progress)

    // As it is in the pill, and as it is in the bubble. One of them is all there before the other
    // one leaves, or the ring that both of them have would get darker on the way.
    component Picture: Item {
        id: picture

        property string key: ""
        // From 0, in the pill, to 1, in the bubble.
        property real out: 0
        readonly property var provider: pictures.app.activities.providerByKey(key)
        readonly property int sizeInPill: Theme.pillHeight - 2 * Theme.pillInset
        readonly property int sizeInBubble: pictures.island.bubbleSize - 2 * Theme.bubbleInset
        readonly property real size: sizeInPill + (sizeInBubble - sizeInPill) * out
        readonly property real change: Math.max(0, Math.min(1, (out - 0.3) / 0.4))

        y: pictures.height / 2

        Loader {
            anchors.centerIn: parent
            width: picture.sizeInPill
            height: width
            scale: picture.size / width
            // Never quite gone: the first time it is drawn takes longer than a frame.
            opacity: Math.max(0.004, Math.min(1, 2 - 2 * picture.change))
            sourceComponent: picture.provider?.visualComponent ?? null
        }

        Loader {
            anchors.centerIn: parent
            width: picture.sizeInBubble
            height: width
            scale: picture.size / width
            opacity: Math.max(0.004, Math.min(1, 2 * picture.change))
            sourceComponent: picture.provider?.bubbleComponent ?? null
        }
    }

    Picture {
        key: pictures.trade.toBubble
        x: pictures.places.outward
        out: pictures.trade.progress
        scale: 1 - 0.35 * pictures.places.near
        // There is nothing to hide behind if the island is transparent.
        opacity: pictures.island.seesThrough ? 1 - Math.max(0, Math.min(1, (pictures.places.near - 0.6) / 0.3)) : 1
    }

    Picture {
        key: pictures.trade.toPill
        x: pictures.places.inward
        out: 1 - pictures.trade.progress
        scale: 1 + 0.08 * pictures.places.near

        // What the other one passes behind.
        Rectangle {
            z: -1
            visible: !pictures.island.seesThrough
            anchors.centerIn: parent
            width: Theme.pillHeight - Theme.pillInset
            height: width
            radius: width / 2
            color: Theme.island
        }
    }
}
