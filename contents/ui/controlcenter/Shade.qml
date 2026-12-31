import QtQuick
import "../theme"

// At an edge of something that scrolls: there is more this way.
Rectangle {
    id: shade

    required property Item view
    property bool atTop: false

    anchors.left: view.left
    anchors.right: view.right
    anchors.top: atTop ? view.top : undefined
    anchors.bottom: atTop ? undefined : view.bottom
    height: Theme.px(28)
    rotation: atTop ? 180 : 0
    visible: opacity > 0

    gradient: Gradient {
        GradientStop {
            position: 0
            color: Qt.alpha(Theme.island, 0)
        }

        GradientStop {
            position: 1
            color: Theme.island
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.quickDuration
        }
    }
}
