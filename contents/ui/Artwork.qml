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
    readonly property bool ready: image.status === Image.Ready

    Rectangle {
        anchors.fill: parent
        visible: !artwork.ready
        radius: artwork.radius
        color: artwork.background
    }

    Image {
        id: image

        anchors.fill: parent
        source: String(artwork.source ?? "")
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(256, 256)
        visible: artwork.ready
        layer.enabled: visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSpreadAtMax: 1
            maskSpreadAtMin: 1
            maskThresholdMin: 0.5
            maskSource: ShaderEffectSource {
                sourceItem: Rectangle {
                    width: image.width
                    height: image.height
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
