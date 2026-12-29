import QtQuick
import "theme"

Item {
    id: bar

    // 0 to 1
    property real value: 0
    property color color: Theme.sea
    // It is being dragged and must not lag behind.
    property bool dragged: false

    implicitHeight: Theme.px(4)

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.raised
    }

    Rectangle {
        width: Math.max(height, parent.width * Math.max(0, Math.min(1, bar.value)))
        height: parent.height
        radius: height / 2
        color: bar.color

        Behavior on width {
            enabled: !bar.dragged

            NumberAnimation {
                duration: Theme.progressDuration
                easing.type: Easing.OutCubic
            }
        }
    }
}
