import QtQuick
import QtQuick.Effects
import org.kde.kirigami as Kirigami
import "../theme"

// The icon or picture of a notification, on a round or rounded background.
Item {
    id: visual

    property var source: null
    // A picture fills it; an icon stands in the middle.
    property bool isPicture: false
    property real radius: Math.min(width, height) / 2

    Rectangle {
        anchors.fill: parent
        radius: visual.radius
        color: Theme.raised
    }

    Kirigami.Icon {
        id: icon

        anchors.fill: parent
        anchors.margins: visual.isPicture ? 0 : Math.round(visual.width * 0.17)
        source: visual.source
        fallback: "notifications"
        // Only for icons of a single colour, which would be dark with a light colour scheme.
        color: Theme.text
        roundToIconSize: false
        layer.enabled: visual.isPicture
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSpreadAtMax: 1
            maskSpreadAtMin: 1
            maskThresholdMin: 0.5
            maskSource: ShaderEffectSource {
                sourceItem: Rectangle {
                    width: icon.width
                    height: icon.height
                    radius: visual.radius
                }
            }
        }
    }
}
