import QtQuick
import ".."
import "../theme"

// What is in the pill now. When the activity changes, the old one fades into the new one.
Item {
    id: face

    required property var app
    property bool live: true
    readonly property string key: app.island.pillKey
    property var keys: [key, ""]
    property int current: 0

    onKeyChanged: {
        const next = 1 - current;
        keys = next === 0 ? [key, keys[1]] : [keys[0], key];
        current = next;
    }

    // Something is listening.
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: Theme.px(5)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.px(5)
        height: width
        radius: width / 2
        color: Theme.mint
        scale: face.app.microphoneShown && !face.app.microphone.muted ? 1 : 0
        visible: scale > 0

        Behavior on scale {
            NumberAnimation {
                duration: Theme.fadeInDuration
                easing.type: Easing.OutBack
            }
        }
    }

    // There is something new in the list. Above the other one if both are there.
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: Theme.px(5)
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: face.app.microphoneShown ? -Theme.px(face.app.microphone.muted ? 10 : 8) : 0
        width: Theme.px(5)
        height: width
        radius: width / 2
        color: Theme.sand
        scale: face.app.unreadShown ? 1 : 0
        visible: scale > 0

        Behavior on scale {
            NumberAnimation {
                duration: Theme.fadeInDuration
                easing.type: Easing.OutBack
            }
        }
    }

    // It is listening, but hears nothing.
    Glyph {
        anchors.right: parent.right
        anchors.rightMargin: Theme.px(2)
        anchors.verticalCenter: parent.verticalCenter
        name: "mic-off"
        size: Theme.px(12)
        weight: 2.6
        color: Theme.coral
        scale: face.app.microphoneShown && face.app.microphone.muted ? size / 12 : 0
        visible: scale > 0
    }

    Repeater {
        model: 2

        Fader {
            id: slot

            required property int index
            readonly property string key: face.keys[index]
            readonly property real swipe: face.app.activities.providerByKey(key)?.dismissable ? face.app.island.swipe : 0

            x: swipe
            width: face.width
            height: face.height
            shown: face.current === index
            opacity: presence * (1 - Math.min(1, Math.abs(swipe) / Math.max(1, width)))

            PillContent {
                anchors.fill: parent
                app: face.app
                key: slot.key
                current: slot.shown
                live: face.live && slot.visible
            }
        }
    }
}
