import QtQuick
import org.kde.kirigami as Kirigami

// The outline in the grid of where a dragged tile would go.
Rectangle {
    id: preview

    property string iconName: ""
    property bool refused: false

    radius: Math.min(18, Math.min(width, height) / 2)
    color: refused ? "#211516" : "#171824"
    border.color: refused ? "#ff453a" : "#8e8eff"
    border.width: 2
    opacity: 0.92

    Behavior on x {
        NumberAnimation {
            duration: 105
            easing.type: Easing.OutCubic
        }
    }

    Behavior on y {
        NumberAnimation {
            duration: 105
            easing.type: Easing.OutCubic
        }
    }

    Behavior on width {
        NumberAnimation {
            duration: 105
            easing.type: Easing.OutCubic
        }
    }

    Behavior on height {
        NumberAnimation {
            duration: 105
            easing.type: Easing.OutCubic
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: 110
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 5
        radius: Math.max(1, parent.radius - 5)
        color: "transparent"
        border.color: preview.refused ? "#693234" : "#3e4052"
        border.width: 1
        opacity: 0.85
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: Math.max(16, Math.min(30, parent.width - 18, parent.height - 18))
        height: width
        source: preview.iconName
        color: preview.refused ? "#ffb4ae" : "#d8d8ff"
        opacity: 0.62
    }
}
