import QtQuick
import QtQuick.Effects
import "theme"

// A picture with rounded corners, or a drawn symbol while there is none.
Item {
    id: artwork

    property var source: ""
    property real cornerRadius: Math.min(width, height) / 2
    // The symbol, see IslandGlyph.qml.
    property string mode: "media"
    property real progress: 0
    property bool playing: false
    property real glyphSize: width * 0.74
    property bool bordered: false

    readonly property bool hasSource: source !== undefined && source !== null && String(source).length > 0
    readonly property bool ready: hasSource && image.status === Image.Ready
    readonly property real safeProgress: isFinite(Number(progress)) ? Math.max(0, Math.min(1, Number(progress))) : 0

    Rectangle {
        anchors.fill: parent
        radius: artwork.cornerRadius
        color: Theme.card
        border.color: Theme.edge
        border.width: artwork.bordered ? 1 : 0
    }

    Image {
        id: image

        anchors.fill: parent
        source: artwork.hasSource ? artwork.source : ""
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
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
                    radius: artwork.cornerRadius
                    color: "white"
                }
            }
        }
    }

    IslandGlyph {
        anchors.centerIn: parent
        width: artwork.glyphSize
        height: width
        mode: artwork.mode
        progress: artwork.safeProgress
        playing: artwork.playing
        visible: !artwork.ready
    }
}
