import QtQuick
import ".."
import "../theme"

// The place in the grid where a dragged tile would go.
Rectangle {
    id: preview

    property string glyph: ""
    property bool refused: false
    readonly property color accent: refused ? Theme.coral : Theme.accent

    radius: Math.min(Theme.radiusTile, width / 2, height / 2)
    color: Qt.alpha(accent, 0.14)
    border.color: accent
    border.width: 1.5

    // It appears where the tile is, and only moves from there.
    property bool settled: false

    onVisibleChanged: {
        settled = false;
        if (visible) {
            appearing.restart();
            Qt.callLater(() => settled = preview.visible);
        }
    }

    NumberAnimation {
        id: appearing

        target: preview
        property: "opacity"
        from: 0
        to: 1
        duration: Theme.quickDuration
    }

    component Glide: NumberAnimation {
        duration: Theme.fadeInDuration
        easing.type: Easing.OutCubic
    }

    Behavior on x {
        enabled: preview.settled

        Glide {
        }
    }

    Behavior on y {
        enabled: preview.settled

        Glide {
        }
    }

    Behavior on width {
        enabled: preview.settled

        Glide {
        }
    }

    Behavior on height {
        enabled: preview.settled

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
