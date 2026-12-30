import QtQuick
import ".."
import "../theme"

// The round part of what the idle pill shows: a ring with a symbol or the hands of a clock in it,
// or a picture. See IdleThings.qml.
Item {
    id: visual

    property var thing: null
    readonly property bool small: width < Theme.px(20)

    Ring {
        anchors.fill: parent
        visible: (visual.thing?.ring ?? -1) >= 0
        thickness: visual.small ? Theme.px(2) : Theme.px(2.5)
        value: visual.thing?.ring ?? -1
        color: visual.thing?.color ?? Theme.progress

        Glyph {
            anchors.centerIn: parent
            // In a small ring next to a percentage, everybody knows that this is the battery.
            visible: name !== "" && !(visual.small && name === "battery")
            name: visual.thing?.glyph ?? ""
            size: parent.width * (visual.small ? 0.58 : 0.54)
            weight: visual.small ? 2.6 : 2.1
            color: visual.small ? visual.thing?.color ?? Theme.text : Theme.text
        }

        // As on a clock, with the time as it is.
        Repeater {
            model: visual.thing?.hands ? 2 : 0

            Rectangle {
                required property int index
                readonly property bool hours: index === 0
                readonly property date now: visual.clock.now

                x: (parent.width - width) / 2
                y: parent.height / 2 - height + width / 2
                width: Math.max(1.5, parent.width * 0.08)
                height: parent.width * (hours ? 0.2 : 0.29)
                radius: width / 2
                color: Theme.text
                antialiasing: true
                transformOrigin: Item.Bottom
                rotation: hours ? (now.getHours() % 12 + now.getMinutes() / 60) * 30 : now.getMinutes() * 6
            }
        }
    }

    // For the hands.
    property var clock: null

    Artwork {
        anchors.fill: parent
        visible: (visual.thing?.picture ?? "") !== ""
        source: visual.thing?.picture ?? ""
        glyph: visual.thing?.glyph ?? ""
    }
}
