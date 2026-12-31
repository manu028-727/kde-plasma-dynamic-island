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

    readonly property alias alerts: alerts
    readonly property alias audio: audio
    readonly property alias bluetooth: bluetooth
    readonly property alias brightness: brightness
    readonly property alias camera: camera
    readonly property alias clock: clock
    readonly property alias focusTimer: focusTimer
    readonly property alias jobs: jobs
    readonly property alias kdeConnect: kdeConnect
    readonly property alias keyboardLayouts: keyboardLayouts
    readonly property alias levels: levels
    readonly property alias media: media
    readonly property alias microphone: microphone
    readonly property alias network: network
    readonly property alias notifications: notifications
    readonly property alias outbox: outbox
    readonly property alias popups: popups
    readonly property alias batteries: batteries
    readonly property alias plainTimer: plainTimer
    readonly property alias power: power
    readonly property alias session: session
    readonly property alias turns: turns

    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal || Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property var screens: Placement.screensFrom(Application.screens)
    // Plasma keeps a removed widget for a minute, in case that is undone.
    property bool removed: false
    readonly property bool microphoneShown: settings.microphoneDotEnabled && microphone.inUse
    readonly property bool cameraShown: settings.cameraSignEnabled && camera.inUse
    // The pointer is on the closed island.
    property bool pointedAt: false
    // The island asks how long the plain timer shall run.
    property bool settingTimer: false
    // What has been chosen so far.
    property int setupMinutes: 10
    // The device of KDE Connect that is open, by its id.
    property string shownDevice: ""
    // The list that is open, by the name of its tile, and how many rows it has.
    property string shownList: ""
    property int listRows: 0
    readonly property string unreadText: unreadShown ? i18np("%1 new notification", "%1 new notifications", turns.unread) : ""
    readonly property bool unreadShown: settings.unreadDotEnabled && turns.unread > 0 && island.pillKey !== "notice"
    readonly property bool controlCenterOpen: island.goal === "control"
    readonly property bool outOfSight: fullScreenWatch.active && settings.hideInFullScreen
    // The control center opens with this tile in view, "" for the top.
    property string wantedTile: ""
    // How far down it is. It comes back like that from something that was opened in it.
    property real controlCenterScroll: 0
    // When it last moved, or was told to: the wheel belongs to it until it has come to rest, and
    // not to a slider that gets under the pointer on the way.
    property double scrolledAt: 0

    // For a screen reader: what only the island shows. PillGestures.qml passes it on.
    signal said(string text)

    function say(parts) {
        said(parts.filter((part) => part.length > 0).join(". "));
    }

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

    // The whole notification, with its buttons.
    function lookAt(key) {
        turns.look(key);
        island.look("notice");
    }

    // What has become of something that the user has just done. It opens by itself.
    function tell(alert, seconds) {
        alerts.tell(alert, seconds);
        island.announce("alert");
    }

    // From the KDE Connect tile: one device with all that can be done with it.
    function showDevice(id) {
        const device = kdeConnect.deviceById(id);
        say([device?.name ?? "", device ? kdeConnect.stateOf(device) : ""]);
        shownDevice = id;
        island.look("device");
    }

    // From a tile that is too small for it: the list with everything in it.
    function showList(id) {
        shownList = id;
        listRows = listActivity.countOf(id);
        say([controlLayout.names[id]]);
        island.look("list");
    }

    // Before the answer opens. What was open before comes back by itself.
    function sendingIsOver() {
        if (island.goal === "send" && island.interrupted.length === 0)
            island.close();

    }

    function setTimer() {
        setupMinutes = settings.timerMinutes;
        settingTimer = true;
        if (island.goal === "control")
            island.look("setup");
        else
            island.show("setup", true);
    }

    function startTimer(minutes) {
        Plasmoid.configuration.timerMinutes = minutes;
        plainTimer.startPlain(minutes);
        settingTimer = false;
        // The pill shows it from now on. The control center comes back by itself.
        if (island.goal === "setup" && island.interrupted.length === 0)
            island.close();

    }

    function startFocus(kind) {
        focusTimer.start(kind);
        settingTimer = false;
        if (island.goal === "setup" && island.interrupted.length === 0)
            island.close();

    }

    // A timer is over. Each has a function of its own, or callLater() would only keep the last
    // one if both are over at once.
    function announceFocus() {
        island.announce("timer");
    }

    function announcePlainTimer() {
        island.announce("plainTimer");
    }

    // From the system's own collection. Not as a notification sound: "Do not disturb" would mute
    // that, but whoever sets a timer wants to hear it.
    function ring() {
        if (settings.timerSoundEnabled)
            commandRunner.run("IFS=:; for d in ${XDG_DATA_DIRS:-/usr/local/share:/usr/share}; do for t in ocean freedesktop; do f=\"$d/sounds/$t/stereo/alarm-clock-elapsed.oga\"; if [ -e \"$f\" ]; then pw-play --media-role=Alarm \"$f\" || paplay \"$f\"; exit; fi; done; done");

    }

    function showNotifications() {
        wantedTile = "notifications";
        island.showControlCenter();
    }

    // The copy that followed the pointer goes once all of the island is in its new place.
    function landWhenDrawn() {
        if (!pillWindow.drawnRequested && !(bubbleWindow.visible && bubbleWindow.drawnRequested))
            islandMover.landed();

    }

    function openSettings() {
        Plasmoid.internalAction("configure")?.trigger();
    }

    function refreshConnections() {
        network.refresh();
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
    onOutOfSightChanged: {
        if (outOfSight)
            island.vanish();

    }
    onControlCenterOpenChanged: {
        if (!controlCenterOpen)
            return ;

        plasmaWidget.check();
        keyboardLayouts.stop();
        refreshConnections();
        desktopAccent.read();
    }
    // So that the control center has something to show the first time it opens.
    Component.onCompleted: {
        Qt.callLater(() => Theme.settled = true);
        refreshConnections();
        plasmaWidget.check();
    }

    fullRepresentation: HostPlaceholder {
        editing: Plasmoid.containment?.corona?.editMode ?? false
        inPanel: root.inPanel
    }

    // The shortcut from the widget's settings, also for when the island is out of sight.
    Connections {
        function onActivated() {
            island.toggleControlCenter();
        }

        function onDestroyedChanged(destroyed) {
            root.removed = destroyed;
            if (destroyed)
                island.vanish();

        }

        target: Plasmoid
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Open Control Center")
            icon.name: "configure-shortcuts"
            onTriggered: island.showControlCenter()
        },
        PlasmaCore.Action {
            text: i18n("Reset Island Position")
            icon.name: "edit-undo"
            onTriggered: root.resetPosition()
        }
    ]

    Settings {
        id: settings
    }

    // The theme is shared by everything the island is drawn with.
    Binding {
        target: Theme
        property: "size"
        value: settings.islandSize
    }

    Binding {
        target: Theme
        property: "textSize"
        value: settings.textSize
    }

    Binding {
        target: Theme
        property: "transparency"
        value: settings.transparency
    }

    DesktopAccent {
        id: desktopAccent

        commands: commandRunner
        watched: settings.accentSource === "plasma"
    }

    AccentChoice {
        id: accentChoice

        base: settings.accentSource === "plasma" ? desktopAccent.color : settings.accentSource === "custom" ? settings.accentColor : Theme.sea
        song: settings.accentFromMusic && settings.mediaActivityEnabled && media.active ? media.artworkColor : "transparent"
    }

    Binding {
        target: Theme
        property: "wantedAccent"
        value: accentChoice.wanted
    }

    // ---- What is going on ----

    Commands {
        id: commandRunner
    }

    Alerts {
        id: alerts

        power: root.power
        bluetooth: root.bluetooth
        watching: settings.alertActivityEnabled
        onRaised: {
            island.hint("alert");
            root.say([title, subtitle]);
        }
    }

    Audio {
        id: audio
    }

    Bluetooth {
        id: bluetooth

        pairing.onWindowWanted: session.openSettings("pairing")
    }

    Brightness {
        id: brightness
    }

    Clock {
        id: clock

        watched: !root.outOfSight
    }

    FocusTimer {
        id: focusTimer

        focusMinutes: settings.focusMinutes
        breakMinutes: settings.breakMinutes
        savedText: Plasmoid.configuration.focusTimer
        onSaveRequested: (text) => Plasmoid.configuration.focusTimer = text
        onFinished: {
            Qt.callLater(root.announceFocus);
            root.ring();
            root.say([title, detail]);
        }
    }

    FocusTimer {
        id: plainTimer

        plain: true
        savedText: Plasmoid.configuration.plainTimer
        onSaveRequested: (text) => Plasmoid.configuration.plainTimer = text
        onFinished: {
            Qt.callLater(root.announcePlainTimer);
            root.ring();
            root.say([title, detail]);
        }
    }

    Camera {
        id: camera
    }

    Levels {
        id: levels

        audio: root.audio
        brightness: root.brightness
        microphone: root.microphone
        watching: settings.levelActivityEnabled
        onChanged: {
            // The open music shows the volume by itself, or it would go away while scrolling on it.
            if (kind !== "volume" || island.goal !== "media")
                island.hint("level");

            // Plasma's own pop-up says it otherwise.
            if (settings.replaceLevelPopups)
                levelSpoken.restart();

        }
    }

    // Only where it ends up, not every step.
    Timer {
        id: levelSpoken

        interval: 300
        onTriggered: root.say([levels.title, levels.text])
    }

    Microphone {
        id: microphone
    }

    NotificationCenter {
        id: notifications

        bodyCharacters: settings.notificationBodyCharacters
        plasma: popups.plasma
        inCharge: popups.replacing && !root.removed
        // Before anything is done with it: that widget may just have been switched on or off.
        onArrived: plasmaWidget.check()
    }

    PlasmaWidget {
        id: plasmaWidget

        corona: Plasmoid.containment?.corona ?? null
    }

    NotificationTurns {
        id: turns

        center: notifications
        watching: settings.notificationActivityEnabled
        withJobs: settings.jobActivityEnabled && (popups.plasma.jobsInNotifications ?? true)
        usualMs: settings.notificationPopupMs
        receptive: island.receptive
        onScreen: island.goal === "notice" && !island.blocked
        held: island.hovered || island.bubbleHovered || island.typing
        listOpen: root.controlCenterOpen || root.shownList === "notifications"
        // Also if the island stays there: nothing opens over a full-screen window.
        fullScreen: fullScreenWatch.active
        quiet: popups.silent
        onOpened: island.present("notice")
        onOver: {
            if (looked === "")
                island.leave("notice");

        }
        onSaid: (parts) => {
            // Plasma's own pop-up says it otherwise.
            if (popups.replacing)
                root.say(parts);

        }
    }

    // Closed, or something else has been opened. Not if it comes back in a moment.
    //
    // Later, when the island knows where it goes: one notification that is put away makes room for
    // the next, and that would open while this one is still closing.
    function putAway() {
        const isOver = (key) => island.goal !== key && !island.interrupted.includes(key);
        if (isOver("notice"))
            turns.putAway();

        if (isOver("setup"))
            settingTimer = false;

        if (isOver("device"))
            shownDevice = "";

        if (isOver("list"))
            shownList = "";

        if (island.goal !== "send")
            outbox.putAway();

    }

    Connections {
        function onGoalChanged() {
            Qt.callLater(root.putAway);
        }

        target: island
    }

    PlasmaPopups {
        id: popups

        commands: commandRunner
        leaving: root.removed
        alone: plasmaWidget.missing
        replaceNotifications: settings.replaceNotificationPopups
        replaceLevels: settings.replaceLevelPopups
        previousDoNotDisturb: Plasmoid.configuration.previousDoNotDisturb
        previousOsdEnabled: Plasmoid.configuration.previousOsdEnabled
        onPreviousDoNotDisturbChosen: (text) => Plasmoid.configuration.previousDoNotDisturb = text
        onPreviousOsdEnabledChosen: (text) => Plasmoid.configuration.previousOsdEnabled = text
        onReplacementEnded: Plasmoid.configuration.replaceNotificationPopups = false
    }

    Jobs {
        id: jobs

        notifications: root.notifications
        onStarted: island.announce("job")
    }

    KdeConnect {
        id: kdeConnect

        commands: commandRunner
        savedText: Plasmoid.configuration.deviceStates
        // KDE Connect tells Plasma about the transfer itself.
        onSent: (name, count) => root.tell({
                "glyph": "file",
                "title": i18np("%1 file for %2", "%1 files for %2", count, name),
                "subtitle": i18n("Handed over to KDE Connect")
            }, 3)
        onNotSent: (name) => root.tell({
                "mood": "trouble",
                "glyph": "phone",
                "title": i18n("Not sent"),
                "subtitle": i18n("%1 isn't in reach", name)
            }, 7)
        onSaveRequested: (text) => Plasmoid.configuration.deviceStates = text
    }

    Outbox {
        id: outbox

        kdeConnect: root.kdeConnect
        commands: commandRunner
        open: settings.dropToSendEnabled && !root.removed && !island.blocked && island.goal !== "control" && !fullScreenWatch.active
        onOpened: {
            if (phase === "dragging") {
                island.present("send");
                return ;
            }
            // Now it can be clicked, or chosen with the keyboard.
            if (island.goal !== "send") {
                island.show("send", true);
                return ;
            }
            island.takeKeyboard();
            // A view that was open before isn't read out again.
            root.say([titleFor(content), i18n("Send to…")]);
        }
        onSent: (name, content) => {
            root.sendingIsOver();
            root.tell({
                "glyph": glyphFor(content),
                "title": i18nc("2 files for My phone", "%1 for %2", titleFor(content), name),
                "subtitle": content.refused > 0 ? i18np("%1 other can't be sent", "%1 others can't be sent", content.refused) : i18n("Handed over to KDE Connect")
            }, content.refused > 0 ? 7 : 3);
        }
        onWaits: (name) => {
            root.sendingIsOver();
            // It says what to do.
            island.show("outbox", false);
            root.say([i18n("Waiting for %1", name)]);
        }
        onGaveUp: (name) => root.tell({
                "mood": "trouble",
                "glyph": "phone",
                "title": i18n("Not sent"),
                "subtitle": i18n("%1 didn't come", name)
            }, 10)
        onRefused: {
            root.sendingIsOver();
            root.tell({
                "mood": "trouble",
                "glyph": "file",
                "title": i18n("Not sent"),
                "subtitle": i18n("Only files, links and text can be sent")
            }, 7);
        }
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

        watched: !root.outOfSight
        savedText: Plasmoid.configuration.songPosition
        onSaveRequested: (text) => Plasmoid.configuration.songPosition = text
        onChanged: island.announce("media")
    }

    Network {
        id: network

        commands: commandRunner
        wifi.onWindowOpened: island.close()
        // Nothing else opens while somebody types a password.
        wifi.onAskingChanged: island.typing = network.wifi.asking !== ""
    }

    Power {
        id: power

        clock: root.clock
    }

    Batteries {
        id: batteries

        power: power
        bluetooth: bluetooth
        kdeConnect: kdeConnect
    }

    Session {
        id: session

        commands: commandRunner
        clock: root.clock
        onLeaving: island.vanish()
    }

    // These are only shown in the control center. While the island is closed, nothing runs.
    Timer {
        interval: 30000
        repeat: true
        running: island.inControls
        onTriggered: root.refreshConnections()
    }

    // ---- What the island shows ----

    Activities.ActivityController {
        id: activities

        sharing: settings.bubbleEnabled
        allowed: (key) => settings.bubbleAllows(key)

        providers: [
            Activities.LevelActivity {
                app: root
            },
            Activities.AlertActivity {
                app: root
            },
            Activities.TimerActivity {
                timer: focusTimer
            },
            Activities.TimerActivity {
                timer: plainTimer
            },
            Activities.TimerSetupActivity {
                app: root
            },
            Activities.DeviceActivity {
                app: root
            },
            Activities.ListActivity {
                id: listActivity

                app: root
            },
            Activities.SendActivity {
                app: root
            },
            Activities.WaitingActivity {
                app: root
            },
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
            Activities.GlanceActivity {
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
        preferredSide: settings.bubbleSide
        onBubbleFrameNeeded: bubbleWindow.requestDrawn()
        receiving: outbox.phase !== ""
        blocked: root.removed || root.outOfSight || !islandMover.placed || islandMover.lifted
        calm: fullScreenWatch.active
        hidesWhenIdle: settings.hideWhenIdle
        controlCenterHeight: controlLayout.pageHeight
        highestShare: settings.controlCenterShare
        hasMore: root.microphoneShown || root.cameraShown || root.unreadShown
        onPillFrameNeeded: pillWindow.requestDrawn()
        onClosing: {
            tileDrag.reset();
            controlLayout.endEdit();
        }
        onClosed: {
            keyboardLayouts.stop();
            // Next time, it is no news any more that something couldn't be connected.
            bluetooth.pairing.failedAddress = "";
            network.failedVpn = "";
            network.wifi.reset();
            root.wantedTile = "";
            root.controlCenterScroll = 0;
            controlLayout.focusesButton = false;
            controlLayout.forget();
        }
    }

    ControlLayout {
        id: controlLayout

        savedText: Plasmoid.configuration.controlCenterLayoutJson
        titled: settings.controlCenterTitle
        onSaveRequested: (text) => Plasmoid.configuration.controlCenterLayoutJson = text
        presetsText: Plasmoid.configuration.layoutPresets
        onPresetsSaveRequested: (text) => Plasmoid.configuration.layoutPresets = text
        onSaid: (text) => root.said(text)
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
        bubbleRoom: island.bubbleKey !== "" ? island.bubbleSize + Theme.bubbleGap : 0
        preferredSide: settings.bubbleSide
        copyReady: dragWindow.onScreen
        onPhaseChanged: {
            if (phase !== "landing")
                return ;

            pillWindow.requestDrawn();
            if (bubbleWindow.shown)
                bubbleWindow.requestDrawn();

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
        bubble: bubbleWindow
        firstStage: firstStageWindow
        secondStage: secondStageWindow
        mayReopen: island.front === 0 && island.nextFront === 0 && !islandMover.lifted
    }

    FullScreenWatch {
        id: fullScreenWatch

        screen: islandMover.screen
    }

    // ---- The windows ----

    PillWindow {
        id: pillWindow

        app: root
        mover: islandMover
        wanted: islandMover.placed && !root.removed && !root.outOfSight && (!island.hidden || island.presence > 0)
        shown: island.pillShown
        listens: !island.open
        replaced: dragWindow.onScreen && islandMover.phase !== "landing"
        onDrawn: {
            root.landWhenDrawn();
            island.pillDrawn();
        }
    }

    BubbleWindow {
        id: bubbleWindow

        app: root
        mover: islandMover
        wanted: island.bubbleKey !== "" && pillWindow.wanted
        replaced: dragWindow.onScreen && islandMover.phase !== "landing"
        onDrawn: {
            root.landWhenDrawn();
            island.bubbleDrawn();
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
