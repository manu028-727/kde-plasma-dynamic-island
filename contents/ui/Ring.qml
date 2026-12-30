import QtQuick
import QtQuick.Shapes
import "theme"

// How far along something is: a song, a download, the battery. What it is goes inside.
Item {
    id: ring

    // 0 to 1, or less than 0 for no ring at all.
    property real value: 0
    property color color: Theme.progress
    property color trackColor: Theme.raised
    property real thickness: Theme.px(2)
    readonly property real radius: Math.min(width, height) / 2 - thickness / 2
    readonly property real sweep: 360 * Math.max(0, Math.min(1, value))
    property real shownSweep: sweep

    // It starts with its value, or it would grow from nothing in each window that the island
    // goes on in.
    property bool settled: false

    function settle() {
        settled = true;
    }

    Component.onCompleted: Qt.callLater(settle)

    Behavior on shownSweep {
        enabled: ring.settled

        NumberAnimation {
            duration: Theme.progressDuration
            easing.type: Easing.OutCubic
        }
    }

    Shape {
        anchors.fill: parent
        visible: ring.value >= 0
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: ring.trackColor
            strokeWidth: ring.thickness
            fillColor: "transparent"

            PathAngleArc {
                centerX: ring.width / 2
                centerY: ring.height / 2
                radiusX: ring.radius
                radiusY: ring.radius
                startAngle: 0
                sweepAngle: 360
            }
        }

        ShapePath {
            strokeColor: ring.shownSweep > 0.5 ? ring.color : "transparent"
            strokeWidth: ring.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: ring.width / 2
                centerY: ring.height / 2
                radiusX: ring.radius
                radiusY: ring.radius
                startAngle: -90
                sweepAngle: ring.shownSweep
            }
        }
    }
}
