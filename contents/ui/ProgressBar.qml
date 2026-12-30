import QtQuick
import "theme"

Item {
    id: bar

    // 0 to 1
    property real value: 0
    property color color: Theme.progress
    // It is being dragged and must not lag behind.
    property bool dragged: false
    // It starts with its value, see Ring.qml.
    property bool settled: false

    function settle() {
        settled = true;
    }

    Component.onCompleted: Qt.callLater(settle)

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
            enabled: !bar.dragged && bar.settled

            NumberAnimation {
                duration: Theme.progressDuration
                easing.type: Easing.OutCubic
            }
        }
    }
}
