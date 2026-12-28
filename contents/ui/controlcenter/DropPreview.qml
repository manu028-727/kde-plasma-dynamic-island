import QtQuick
import ".."
import "../theme"

// The place in the grid where a dragged tile would go.
Rectangle {
    id: preview

    property string glyph: ""
    property bool refused: false
    readonly property color accent: refused ? Theme.coral : Theme.sea

    radius: Math.min(Theme.radiusTile, width / 2, height / 2)
    color: Qt.alpha(accent, 0.14)
    border.color: accent
    border.width: 1.5

    component Glide: NumberAnimation {
        duration: Theme.quickDuration
        easing.type: Easing.OutCubic
    }

    Behavior on x {
        Glide {
        }
    }

    Behavior on y {
        Glide {
        }
    }

    Behavior on width {
        Glide {
        }
    }

    Behavior on height {
        Glide {
        }
    }

    Glyph {
        anchors.centerIn: parent
        name: preview.glyph
        size: Math.min(Theme.px(24), parent.width * 0.5, parent.height * 0.5)
        color: preview.accent
    }
}
