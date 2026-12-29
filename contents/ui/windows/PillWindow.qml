import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import ".."
import "../pill"
import "../placement"

// The window of the closed island. It is exactly as large as the pill, so nothing around it
// loses clicks, and it never takes the keyboard.
FloatingWindow {
    id: pillWindow

    required property var app
    required property IslandMover mover
    // Off while one of the stages has taken its place.
    property bool shown: true
    // Off while it is open. Not while the pill only changes its width.
    property bool listens: true
    // Hidden while the copy in DragWindow follows the pointer. This window stays where it is
    // until the drop, because positions measured from a window that moves would jitter.
    property bool replaced: false

    // Its place and size. While something else is shown instead, they only change once this
    // window is really empty: KWin moves a window at once, but its picture changes a frame later.
    readonly property rect wantedPlace: app.island.pillRect
    property rect place: Qt.rect(0, 0, 1, 1)
    property bool empty: false

    onWantedPlaceChanged: takePlace()
    onShownChanged: {
        empty = false;
        if (shown)
            takePlace();
        else
            requestDrawn();
    }
    onDrawn: {
        empty = !shown;
        takePlace();
    }

    function takePlace() {
        if (shown || empty)
            place = wantedPlace;

    }

    targetX: place.x
    targetY: place.y
    takesInput: listens

    mainItem: PlasmaCore.ToolTipArea {
        id: toolTip

        width: view.width
        height: view.height
        active: pillWindow.listens && !pillWindow.mover.lifted && menu.status !== PlasmaExtras.Menu.Open
        // Next to the pill. With a screen edge here, Plasma puts the tooltip on top of it.
        location: PlasmaCore.Types.Floating
        mainText: pillWindow.app.activities.title
        subText: [pillWindow.app.activities.subtitle, pillWindow.app.unreadText, pillWindow.app.microphoneShown ? pillWindow.app.microphone.description : ""].filter((line) => line.length > 0).join("\n")

        PillView {
            id: view

            app: pillWindow.app
            width: pillWindow.place.width
            live: pillWindow.visible && pillWindow.shown
            opacity: pillWindow.settled && pillWindow.shown && !pillWindow.replaced ? pillWindow.app.island.presence : 0
        }

        // Here, because this window is always there.
        ArtColor {
            source: pillWindow.app.media.artwork
            onPicked: (accent) => pillWindow.app.media.artworkColor = accent
        }

        PillGestures {
            anchors.fill: parent
            app: pillWindow.app
            mover: pillWindow.mover
            locked: Plasmoid.configuration.positionLocked
            onMenuRequested: {
                toolTip.hideImmediately();
                menu.openRelative();
            }
        }

        PillMenu {
            id: menu

            visualParent: toolTip
            placement: pillWindow.mover.inTopHalf ? PlasmaExtras.Menu.BottomPosedLeftAlignedPopup : PlasmaExtras.Menu.TopPosedLeftAlignedPopup
            locked: Plasmoid.configuration.positionLocked
            onConfigureRequested: pillWindow.app.openSettings()
            onLockToggled: Plasmoid.configuration.positionLocked = !Plasmoid.configuration.positionLocked
            onResetRequested: pillWindow.app.resetPosition()
            timerRunning: pillWindow.app.focusTimer.active
            focusMinutes: pillWindow.app.focusTimer.focusMinutes
            onTimerRequested: pillWindow.app.focusTimer.active ? pillWindow.app.focusTimer.stop() : pillWindow.app.focusTimer.start("focus")
            onControlCenterRequested: pillWindow.app.island.showControlCenter()
            hasMicrophone: pillWindow.app.microphone.available
            microphoneMuted: pillWindow.app.microphone.muted
            onMicrophoneToggled: pillWindow.app.microphone.toggleMute()
        }
    }
}
