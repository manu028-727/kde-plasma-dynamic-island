import QtQuick
import ".."
import "../theme"

// What is in the pill now. When the activity changes, the old one fades into the new one.
Item {
    id: face

    required property var app
    property bool live: true
    // Where the pill ends. While it changes its width, that isn't where it will end.
    property real end: width
    readonly property string key: app.island.pillKey
    property var keys: [key, ""]
    property int current: 0

    // While it is out of sight, there is nothing to fade.
    property bool seen: true
    // Less than 1 while TradingPictures.qml shows the round picture, and until the text of the
    // new one may be seen.
    property real pictureOpacity: 1
    property real arrival: 1

    onKeyChanged: {
        if (!seen) {
            keys = current === 0 ? [key, ""] : ["", key];
            return ;
        }
        const next = 1 - current;
        keys = next === 0 ? [key, keys[1]] : [keys[0], key];
        current = next;
    }

    // Small signs at the end, one above the other: something new in the list, a camera or the
    // microphone in use.
    Column {
        id: signs

        // Then the outer ones have to stay clear of the round corners.
        readonly property bool full: face.app.unreadShown && face.app.cameraShown && face.app.microphoneShown

        x: face.end - width - Theme.px(2)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.px(12)
        spacing: full ? Theme.px(2) : Theme.px(3)

        Sign {
            shown: face.app.unreadShown
            color: Theme.sand
        }

        Sign {
            shown: face.app.cameraShown
            glyph: "camera"
        }

        Sign {
            shown: face.app.microphoneShown
            glyph: face.app.microphone.muted ? "mic-off" : ""
            color: face.app.microphone.muted ? Theme.coral : Theme.mint
        }
    }

    // A dot, or a symbol where a dot wouldn't say enough.
    component Sign: Item {
        id: sign

        property bool shown: false
        property string glyph: ""
        property color color: Theme.mint

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: signs.full && glyph === "" ? -Theme.px(3) : 0
        width: parent.width
        height: glyph === "" ? Theme.px(5) : Theme.px(11)
        visible: scale > 0
        scale: shown ? 1 : 0

        Behavior on scale {
            NumberAnimation {
                duration: Theme.fadeInDuration
                easing.type: Easing.OutBack
            }
        }

        Rectangle {
            visible: sign.glyph === ""
            anchors.centerIn: parent
            width: Theme.px(5)
            height: width
            radius: width / 2
            color: sign.color
        }

        Glyph {
            visible: sign.glyph !== ""
            anchors.centerIn: parent
            name: sign.glyph || "mic-off"
            size: Theme.px(12)
            weight: 2.6
            color: sign.color
        }
    }

    Repeater {
        model: 2

        Fader {
            id: slot

            required property int index
            readonly property string key: face.keys[index]
            readonly property real swipe: face.app.activities.providerByKey(key)?.dismissable ? face.app.island.swipe : 0

            // The old one keeps its width, or what is at its end would jump to the new end.
            property real held: face.width

            onWidthChanged: {
                if (shown)
                    held = width;

            }
            x: swipe
            width: shown ? face.width : held
            height: face.height
            shown: face.current === index
            opacity: Math.max(faint, presence * (shown ? face.arrival : 1) * (1 - Math.min(1, Math.abs(swipe) / Math.max(1, width))))

            PillContent {
                anchors.fill: parent
                app: face.app
                key: slot.key
                current: slot.shown
                live: face.live && slot.visible
                pictureOpacity: face.pictureOpacity
            }
        }
    }
}
