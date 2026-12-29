import QtQuick
import QtQuick.Effects
import "theme"

// A picture with rounded corners, or a symbol while there is none.
Item {
    id: artwork

    // An address, or nothing.
    property var source: ""
    // What was there before, and how far the new one has faded in over it, from 0 to 1. Whoever
    // changes the picture says so, because the island is drawn in several windows at once and
    // has to look the same in all of them. See Media.qml.
    property var before: ""
    property real blend: 1
    property real radius: Math.min(width, height) / 2
    property string glyph: ""
    property color glyphColor: Theme.textMuted
    property color background: Theme.raised
    readonly property bool ready: image.status === Image.Ready

    Rectangle {
        anchors.fill: parent
        visible: !artwork.ready || artwork.blend < 1
        radius: artwork.radius
        color: artwork.background
    }

    Glyph {
        anchors.centerIn: parent
        visible: !artwork.ready || artwork.blend < 1 && old.status !== Image.Ready
        name: artwork.glyph
        size: artwork.width * 0.56
        color: artwork.glyphColor
    }

    Picture {
        id: old

        source: artwork.blend < 1 ? String(artwork.before ?? "") : ""
    }

    Picture {
        id: image

        source: String(artwork.source ?? "")
        opacity: artwork.blend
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
}
