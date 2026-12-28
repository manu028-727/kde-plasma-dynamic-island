import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import "activities" as Activities
import "controlcenter"
import "island"
import "placement"
import "placement/IslandPlacement.js" as Placement
import "system"
import "theme"
import "windows"

// The widget itself is an invisible host on the desktop. This file only creates the parts of
// the island and connects them:
//   system/         what is going on: media, notifications, volume, network and so on
//   activities/     what of it the pill shows, and how
//   controlcenter/  the grid of tiles
//   island/         whether the island is open
//   placement/      where it is
//   pill/, windows/ how it gets on screen
// The views get this object as "app" and find everything below in it.
PlasmoidItem {
    id: root

    readonly property alias settings: settings
    readonly property alias activities: activities
    readonly property alias island: island
    readonly property alias layout: controlLayout
    readonly property alias tileDrag: tileDrag

    readonly property alias audio: audio
    readonly property alias bluetooth: bluetooth
    readonly property alias brightness: brightness
    readonly property alias clock: clock
    readonly property alias jobs: jobs
    readonly property alias kdeConnect: kdeConnect
    readonly property alias keyboardLayouts: keyboardLayouts
    readonly property alias media: media
    readonly property alias network: network
    readonly property alias notifications: notifications
    readonly property alias power: power
    readonly property alias session: session

    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal || Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property var screens: Placement.screensFrom(Application.screens)
    readonly property bool controlCenterOpen: island.goal === "control"

    // The first position is wherever the widget was dropped. From then on only the saved one
    // counts, until it is reset.
    function placeAtHost() {
        const centre = root.mapToGlobal(root.width / 2, root.height / 2);
        islandMover.putAt(centre.x, centre.y);
    }

    function resetPosition() {
        island.close();
        placeAtHost();
    }

    function openSettings() {
        Plasmoid.internalAction("configure")?.trigger();
    }

    function refreshConnections() {
        network.refresh();
        bluetooth.refresh();
        kdeConnect.refresh();
    }

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.status: activities.busy ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus
    Plasmoid.title: i18n("Dynamic Island")
    // The tooltip belongs to the pill, not to the invisible widget.
    toolTipMainText: ""
    toolTipSubText: ""
    preferredRepresentation: fullRepresentation
    onScreensChanged: positionKeeper.screensMoved()
    onAvailableScreenRectChanged: positionKeeper.panelsMoved()
    onControlCenterOpenChanged: {
        if (!controlCenterOpen)
            return ;

        keyboardLayouts.stop();
        refreshConnections();
    }
    // So that the control center has something to show the first time it opens.
    Component.onCompleted: refreshConnections()

    fullRepresentation: HostPlaceholder {
        editing: Plasmoid.containment?.corona?.editMode ?? false
        inPanel: root.inPanel
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Reset Island Position")
            icon.name: "edit-undo"
            onTriggered: root.resetPosition()
        }
    ]

    Settings {
        id: settings
    }

    // ---- What is going on ----

    Commands {
        id: commandRunner
    }

    Audio {
        id: audio
    }

    Bluetooth {
        id: bluetooth

        commands: commandRunner
    }

    Brightness {
        id: brightness
    }

    Clock {
        id: clock

        watched: !fullScreenWatch.active
    }

    NotificationCenter {
        id: notifications

        bodyCharacters: settings.notificationBodyCharacters
        onArrived: island.announce("notice")
    }

    Jobs {
        id: jobs

        notifications: root.notifications
        onStarted: island.announce("job")
    }

    KdeConnect {
        id: kdeConnect

        commands: commandRunner
    }

    KeyboardLayouts {
        id: keyboardLayouts

        announcesChanges: settings.keyboardLayoutActivityEnabled
        // A little longer than the island stays open, so it closes with the layout in it.
        announcementMs: settings.ongoingPopupMs + 420
        onAnnounced: island.announce("keyboard")
    }

    Media {
        id: media

        watched: !fullScreenWatch.active
        onChanged: island.announce("media")
    }

    Network {
        id: network

        commands: commandRunner
    }

    Power {
        id: power
    }

    Session {
        id: session

        commands: commandRunner
        onLeaving: island.vanish()
    }

    // These are only shown in the control center. While the island is closed, nothing runs.
    Timer {
        interval: 30000
        repeat: true
        running: root.controlCenterOpen
        onTriggered: root.refreshConnections()
    }

    // ---- What the island shows ----

    Activities.ActivityController {
        id: activities

        providers: [
            Activities.KeyboardActivity {
                app: root
            },
            Activities.JobActivity {
                app: root
            },
            Activities.NotificationActivity {
                app: root
            },
            Activities.MediaActivity {
                app: root
            },
            Activities.IdleActivity {
                app: root
            }
        ]
    }

    IslandState {
        id: island

        activities: root.activities
        mover: islandMover
        blocked: fullScreenWatch.active || !islandMover.placed || islandMover.lifted
        onPillFrameNeeded: pillWindow.requestDrawn()
        onClosing: {
            tileDrag.reset();
            controlLayout.cancelEdit();
        }
        onClosed: keyboardLayouts.stop()
    }

    ControlLayout {
        id: controlLayout

        savedText: Plasmoid.configuration.controlCenterLayoutJson
        onSaveRequested: (text) => Plasmoid.configuration.controlCenterLayoutJson = text
    }

    TileDrag {
        id: tileDrag

        layout: controlLayout
    }

    // ---- Where it is ----

    IslandMover {
        id: islandMover

        screens: root.screens
        homeScreen: Placement.nearestScreen(root.screens, root.screenGeometry.x + 1, root.screenGeometry.y + 1)?.name ?? ""
        savedText: Plasmoid.configuration.islandPosition
        pillWidth: island.pillWidth
        pillHeight: Theme.pillHeight
        copyReady: dragWindow.onScreen
        onPhaseChanged: {
            if (phase === "landing")
                pillWindow.requestDrawn();

        }
        onPositionChosen: (text) => Plasmoid.configuration.islandPosition = text
    }

    // Plasma restores where the widget sits a moment after creating it, and later when it is
    // busy. So this waits until the widget has stayed in one place for a while.
    Timer {
        property point lastSeen: Qt.point(NaN, NaN)
        property int calm: 0

        interval: 200
        repeat: true
        running: !islandMover.placed && root.screens.length > 0 && root.width > 0
        onTriggered: {
            const now = root.mapToGlobal(root.width / 2, root.height / 2);
            calm = now.x === lastSeen.x && now.y === lastSeen.y ? calm + 1 : 0;
            lastSeen = now;
            if (calm >= 3)
                root.placeAtHost();

        }
    }

    PositionKeeper {
        id: positionKeeper

        pill: pillWindow
        firstStage: firstStageWindow
        secondStage: secondStageWindow
        mayReopen: island.front === 0 && island.nextFront === 0 && !islandMover.lifted
    }

    FullScreenWatch {
        id: fullScreenWatch

        screen: islandMover.screen
        watching: Plasmoid.configuration.hideInFullScreen
        onActiveChanged: {
            if (active)
                island.vanish();

        }
    }

    // ---- The windows ----

    PillWindow {
        id: pillWindow

        app: root
        mover: islandMover
        wanted: islandMover.placed && !fullScreenWatch.active
        shown: island.pillShown
        listens: !island.open
        replaced: dragWindow.onScreen && islandMover.phase !== "landing"
        onDrawn: {
            islandMover.landed();
            island.pillDrawn();
        }
    }

    DragWindow {
        id: dragWindow

        app: root
        mover: islandMover
    }

    StageWindow {
        id: firstStageWindow

        app: root
        stage: island.stages[0]
    }

    StageWindow {
        id: secondStageWindow

        app: root
        stage: island.stages[1]
    }
}
