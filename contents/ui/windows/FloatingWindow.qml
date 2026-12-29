import QtQuick
import org.kde.plasma.core as PlasmaCore

// A frameless window that stays exactly at targetX, targetY above other windows, on X11 and
// Wayland.
//
// Why a dock window: it is the only type that KWin neither animates nor makes accept the
// keyboard. Notification windows look like the obvious choice, but newer KWin versions slide
// them whenever they open or move, and applet popups take the focus on every click. Among
// docks the one opened last is on top, so a window that stays open has to reopen() after a
// panel has been added.
//
// On Wayland, two things need care:
//   - A new position only takes effect with the next frame, and a window whose content is
//     still does not draw any. Every move therefore asks for one.
//   - KWin moves a window out from under the panels when it opens, gets the focus or changes
//     size, and when the screens change, without telling it. Positions sent afterwards are
//     respected. So a window opens unseen, gets the focus if it wants it, moves one pixel and
//     back, and only then counts as settled. holdPosition() does the same later on.
PlasmaCore.Dialog {
    id: floatingWindow

    property int targetX: 0
    property int targetY: 0
    property bool wanted: true
    property bool takesInput: true
    property bool wantsFocus: false

    // In place. The main item must be transparent until then.
    readonly property bool settled: step === stepSettled
    property int step: 0
    readonly property int stepOpening: 0
    readonly property int stepFocusing: 1
    readonly property int stepNudging: 2
    readonly property int stepReturning: 3
    readonly property int stepSettled: 4
    property bool nudged: false
    property bool reopening: false
    property bool drawnRequested: false

    // Which frame a finished one was. Frames are finished on another thread, so when this one
    // has been busy, several reports arrive at once, some of them from before the last change.
    // A frame that contains the change is one that was begun after it.
    property int framesBegun: 0
    property int framesSynced: 0
    property int frameNeeded: 0
    // Before Plasma 6.4 a window doesn't say when it begins one. Then only the finished ones are
    // counted, and at most two of those can still be from before a change.
    readonly property bool tellsBeginning: floatingWindow.afterAnimating !== undefined && floatingWindow.afterSynchronizing !== undefined

    // Answers requestDrawn(): what the window shows now has reached the screen.
    signal drawn()
    // A frame has taken over everything as it was. What changes now is in the next one, and there
    // is time to work it out.
    signal framePassed()

    function requestDrawn() {
        drawnRequested = true;
        needNewFrame();
    }

    function needNewFrame() {
        frameNeeded = tellsBeginning ? framesBegun + 1 : framesSynced + 3;
        update();
    }

    function holdPosition() {
        if (visible && settled)
            nudged = true;

        needNewFrame();
    }

    function reopen() {
        reopening = true;
        reopenTimer.restart();
    }

    function nextStep() {
        if (step === stepOpening && wantsFocus)
            step = stepFocusing;
        else if (step < stepNudging)
            step = stepNudging;
        else
            step++;

        if (settled)
            patienceTimer.stop();
        else
            patienceTimer.restart();
        needNewFrame();
    }

    title: i18n("Dynamic Island")
    type: PlasmaCore.Dialog.Dock
    location: PlasmaCore.Types.Floating
    backgroundHints: PlasmaCore.Dialog.NoBackground
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | (wantsFocus && step >= stepFocusing ? 0 : Qt.WindowDoesNotAcceptFocus) | (takesInput ? 0 : Qt.WindowTransparentForInput)
    hideOnWindowDeactivate: false
    visible: wanted && !reopening
    x: targetX
    y: targetY + (step === stepNudging || nudged ? 1 : 0)
    onXChanged: update()
    onYChanged: update()
    onWidthChanged: holdPosition()
    onHeightChanged: holdPosition()
    onVisibleChanged: {
        step = stepOpening;
        nudged = false;
        needNewFrame();
        if (visible)
            patienceTimer.restart();
        else
            patienceTimer.stop();
    }
    onActiveChanged: {
        if (active && step === stepFocusing)
            nextStep();
        else if (active)
            holdPosition();
    }
    onFrameSwapped: {
        if (!tellsBeginning) {
            framesSynced++;
            framePassed();
        }

        if (!visible || step === stepFocusing || settled && !nudged && !drawnRequested)
            return ;

        if (framesSynced < frameNeeded) {
            update();
        } else if (!settled) {
            nextStep();
        } else if (nudged) {
            nudged = false;
            needNewFrame();
        } else {
            drawnRequested = false;
            drawn();
        }
    }

    // Not as handlers of the window itself: where it doesn't have them, that would be an error.
    property Connections frames: Connections {
        target: floatingWindow.tellsBeginning ? floatingWindow : null

        function onAfterAnimating() {
            floatingWindow.framesBegun++;
        }

        function onAfterSynchronizing() {
            floatingWindow.framesSynced++;
            floatingWindow.framePassed();
        }
    }

    // In case the focus is not granted, or a frame never comes because the screen is off.
    property Timer patienceTimer: Timer {
        interval: 250
        onTriggered: {
            if (floatingWindow.tellsBeginning)
                floatingWindow.framesSynced = floatingWindow.framesBegun;

            floatingWindow.nextStep();
        }
    }

    property Timer reopenTimer: Timer {
        interval: 50
        onTriggered: floatingWindow.reopening = false
    }
}
