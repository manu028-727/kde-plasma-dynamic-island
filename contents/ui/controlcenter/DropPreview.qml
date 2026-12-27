import QtQuick
import org.kde.kirigami as Kirigami
import "../theme"

// The outline in the grid of where a dragged tile would go.
Rectangle {
    id: preview

    property string iconName: ""
    property bool refused: false

    radius: Math.min(Theme.radiusCard, Math.min(width, height) / 2)
    color: refused ? Qt.alpha(Theme.red, 0.12) : Theme.tileActive
    border.color: refused ? Theme.red : Theme.focus
    border.width: 2
    opacity: 0.92

    Behavior on x {
        NumberAnimation {
            duration: Theme.quickDuration
            easing.type: Easing.OutCubic
        }
    }

    Behavior on y {
        NumberAnimation {
            duration: Theme.quickDuration
            easing.type: Easing.OutCubic
        }
    }

    Behavior on width {
        NumberAnimation {
            duration: Theme.quickDuration
            easing.type: Easing.OutCubic
        }
    }

    Behavior on height {
        NumberAnimation {
            duration: Theme.quickDuration
            easing.type: Easing.OutCubic
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: Theme.quickDuration
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 5
        radius: Math.max(1, parent.radius - 5)
        color: "transparent"
        border.color: preview.refused ? Qt.alpha(Theme.red, 0.4) : Theme.edgeStrong
        border.width: 1
        opacity: 0.85
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: Math.max(16, Math.min(30, parent.width - 18, parent.height - 18))
        height: width
        source: preview.iconName
        color: preview.refused ? Theme.red : Theme.text
        opacity: 0.62
    }
}
