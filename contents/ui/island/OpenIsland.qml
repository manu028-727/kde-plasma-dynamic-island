import QtQuick
import "../controlcenter"
import "../pill"
import "../theme"

// The shape in the open island's window. It starts as the pill, exactly on top of the real
// one, and grows into the activity or the control center.
MouseArea {
    id: openIsland

    required property var app
    // Where the pill is inside this window.
    required property real pillX
    required property real pillY
    readonly property IslandState island: app.island
    readonly property bool showsControlCenter: island.page === "control"

    // 0 is the pill, 1 the open island.
    property real morph: island.open ? 1 : 0

    function between(closed, open) {
        return closed + (open - closed) * morph;
    }

    hoverEnabled: true
    focus: island.takesFocus
    Accessible.role: Accessible.Grouping
    Accessible.name: i18n("Dynamic Island")
    Accessible.description: app.activities.title + ". " + app.activities.subtitle
    onMorphChanged: {
        if (morph === 0)
            island.shrunk();

    }
    Keys.onEscapePressed: {
        if (app.tileDrag.busy)
            app.tileDrag.reset();
        else if (app.layout.editing)
            app.layout.cancelEdit();
        else
            island.close();
    }
    onClicked: island.close()

    Behavior on morph {
        NumberAnimation {
            duration: Theme.morphDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.2, 0.82, 0.18, 1, 1, 1]
        }
    }

    Rectangle {
        x: openIsland.between(openIsland.pillX, 0)
        y: openIsland.between(openIsland.pillY, 0)
        width: openIsland.between(openIsland.app.pillWidth, openIsland.width)
        height: openIsland.between(openIsland.app.pillHeight, openIsland.height)
        radius: openIsland.between(openIsland.app.pillHeight / 2, openIsland.showsControlCenter ? Theme.radiusControlCenter : Theme.radiusActivity)
        color: Theme.island
        border.color: Theme.islandEdge
        border.width: 1
        clip: true

        Loader {
            anchors.fill: parent
            anchors.margins: openIsland.showsControlCenter ? Theme.paddingControlCenter : Theme.paddingActivity
            opacity: Math.max(0, (openIsland.morph - 0.42) / 0.58)
            visible: opacity > 0
            sourceComponent: openIsland.showsControlCenter ? controlCenter : openIsland.app.activities.expandedComponentFor(openIsland.island.activity)
        }

        PillContent {
            app: openIsland.app
            opacity: Math.max(0, (0.34 - openIsland.morph) / 0.34)
            visible: opacity > 0
        }
    }

    Component {
        id: controlCenter

        ControlCenterPage {
            app: openIsland.app
        }
    }
}
