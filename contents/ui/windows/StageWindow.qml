import QtQuick
import QtQuick.Controls as QQC2
import "../controlcenter"
import "../island"

// A window for the open island, or for the pill while it changes its width. See
// IslandState.qml for why there are two of them.
FloatingWindow {
    id: stageWindow

    required property var app
    required property var stage
    readonly property IslandState island: app.island
    readonly property bool inFront: island.front > 0 && island.stages[island.front - 1] === stage && (island.nextFront === 0 || island.nextFront === island.front)
    readonly property bool leads: island.front > 0 && island.stages[island.front - 1] === stage
    property bool hadFocus: false

    wanted: stage.mapped
    takesInput: !stage.onlyPill
    wantsFocus: island.takesFocus && !stage.onlyPill
    targetX: stage.area.x
    targetY: stage.area.y
    onDrawn: island.stageDrawn(stage)
    onDismissed: island.vanish()
    onFramePassed: {
        if (!leads)
            return ;

        island.beat.frame();
        if (island.beat.running)
            update();

    }
    onActiveChanged: {
        const leftIt = hadFocus && !active;
        hadFocus = active;
        if (leftIt && inFront && !island.menuOpen)
            island.close();

    }

    property Connections requests: Connections {
        function onFrameNeeded() {
            stageWindow.requestDrawn();
        }

        target: stageWindow.stage
    }

    // The first frame of a movement. Each one asks for the next.
    property Connections movements: Connections {
        function onRunningChanged() {
            if (stageWindow.leads && stageWindow.island.beat.running)
                stageWindow.update();

        }

        target: stageWindow.island.beat
    }

    mainItem: Item {
        id: host

        width: stageWindow.stage.area.width
        height: stageWindow.stage.area.height
        opacity: stageWindow.settled ? Math.min(stageWindow.island.presence, stageWindow.island.shareOf(stageWindow.stage)) : 0

        // Tooltips are drawn in this layer over the whole window. When a window changes its size,
        // Qt may compare the new size with the old one and moves the layer by half of the
        // difference. It then stays there, and all tooltips are in the wrong place.
        Connections {
            function onXChanged() {
                target.x = 0;
            }

            function onYChanged() {
                target.y = 0;
            }

            target: host.QQC2.Overlay.overlay
        }

        Loader {
            anchors.fill: parent
            // A Loader is a focus scope: without this, Esc never reaches the page inside.
            focus: true
            active: stageWindow.stage.mapped || stageWindow.stage.kept
            sourceComponent: IslandSurface {
                app: stageWindow.app
                stage: stageWindow.stage
            }
        }

        // Tiles are dragged in the coordinates of this item.
        Binding {
            target: stageWindow.app.tileDrag
            property: "host"
            value: host
            when: stageWindow.inFront
            restoreMode: Binding.RestoreNone
        }

        DragGhost {
            visible: stageWindow.inFront && opacity > 0
            drag: stageWindow.app.tileDrag
        }
    }
}
