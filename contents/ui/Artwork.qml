import QtQuick
import QtQuick.Effects
import "theme"

// A picture with rounded corners, or a symbol while there is none.
Item {
    id: artwork

    // An address, or nothing.
    property var source: ""
    property real radius: Math.min(width, height) / 2
    property string glyph: ""
    property color glyphColor: Theme.textMuted
    property color background: Theme.raised
    readonly property string wanted: String(source ?? "")
    // What was there before, until the new picture has faded in over it.
    property string previous: ""
    property string last: ""
    readonly property bool ready: image.status === Image.Ready || before.status === Image.Ready

    onWantedChanged: {
        if (last !== "" && wanted !== "" && image.shown) {
            previous = last;
            image.shown = false;
        } else if (wanted === "") {
            previous = "";
            image.shown = false;
        }
        last = wanted;
        image.take();
    }

    Rectangle {
        anchors.fill: parent
        visible: !artwork.ready
        radius: artwork.radius
        color: artwork.background
    }

    Picture {
        id: before

        source: artwork.previous
    }

    Picture {
        id: image

        property bool shown: false

        // One that has been loaded before is there at once. That is so when the island goes on in
        // another window, and there it must look the same.
        function take() {
            if (status !== Image.Ready || shown || source.toString() !== Qt.resolvedUrl(artwork.wanted).toString())
                return ;

            shown = true;
            if (artwork.previous !== "" || late)
                fade.restart();
            else
                opacity = 1;
        }

        property bool late: false

        source: artwork.wanted
        onStatusChanged: {
            if (status === Image.Loading)
                late = true;

            take();
        }
        Component.onCompleted: take()

        NumberAnimation on opacity {
            id: fade

            running: false
            from: 0
            to: 1
            duration: Theme.fadeInDuration
            onFinished: artwork.previous = ""
        }
    }

    component Picture: Image {
        id: picture

        anchors.fill: parent
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(256, 256)
        visible: status === Image.Ready
        layer.enabled: visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSpreadAtMax: 1
            maskSpreadAtMin: 1
            maskThresholdMin: 0.5
            maskSource: ShaderEffectSource {
                sourceItem: Rectangle {
                    width: picture.width
                    height: picture.height
                    radius: artwork.radius
                }
            }
        }
    }

    Glyph {
        anchors.centerIn: parent
        visible: !artwork.ready
        name: artwork.glyph
        size: artwork.width * 0.56
        color: artwork.glyphColor
    }
}
