import QtQuick
import "../activities"

// Whether the island is open and what it shows.
//
// The closed and the open island are two windows, which swap places while both show the same
// pill. Opening waits for the first frame of the open one, closing for the first frame of the
// closed one, so there is never a gap between them.
Item {
    id: island

    required property ActivityController activities
    // Nothing opens now: the island is being moved, hidden, or not placed yet.
    property bool blocked: false

    // "activity" or "control"
    property string page: "control"
    property string requestedActivity: "auto"
    readonly property string activity: activities.keyFor(requestedActivity)

    // The shape is, or is becoming, the open one.
    property bool open: false
    // The open island's window exists. It does from before the shape grows until it has shrunk.
    property bool mapped: false
    property bool pillHidden: false
    // "opening" or "closing" while waiting for the other window's frame.
    property string handover: ""

    property bool takesFocus: false
    property bool focused: false
    property bool menuOpen: false

    // Asks for popupDrawn() and pillDrawn(), once that window shows the pill.
    signal popupFrameNeeded()
    signal pillFrameNeeded()
    signal closing()
    signal closed()

    // Only something the user has clicked open takes the keyboard, for Esc and for closing
    // when another window is clicked.
    function show(newPage, autoClose, takeFocus) {
        if (blocked)
            return ;

        const wasMapped = mapped;
        autoCloseTimer.stop();
        page = newPage;
        if (!wasMapped) {
            menuOpen = false;
            focused = false;
            takesFocus = false;
        }
        if (takeFocus)
            takesFocus = true;

        mapped = true;
        if (wasMapped && handover !== "opening") {
            handover = "";
            handoverTimer.stop();
            pillHidden = true;
            open = true;
        } else {
            handover = "opening";
            handoverTimer.restart();
            popupFrameNeeded();
        }
        if (autoClose)
            autoCloseTimer.restart();

    }

    function showActivity(key, autoClose, takeFocus) {
        requestedActivity = activities.keyFor(key);
        show("activity", autoClose, takeFocus);
    }

    function showControlCenter() {
        show("control", false, true);
    }

    function toggleControlCenter() {
        if (open && page === "control")
            close();
        else
            showControlCenter();
    }

    function pillClicked() {
        if (mapped)
            close();
        else if (activities.busy)
            showActivity("auto", false, true);
        else
            showControlCenter();
    }

    // Something has happened: show it for a moment, unless something more important is there.
    function announce(key) {
        if (activities.keyFor(key) !== key)
            return ;

        if (open && page === "activity" && autoCloseTimer.running && activities.priorityFor(key) < activities.priorityFor(requestedActivity))
            autoCloseTimer.restart();
        else
            showActivity(key, true, false);
    }

    function takeFocus() {
        takesFocus = true;
    }

    function close() {
        if (!mapped)
            return ;

        // The keyboard is given back once the window closes. Asking for it again while it is
        // still open, because of a quick second click, would confuse KWin.
        autoCloseTimer.stop();
        menuOpen = false;
        closing();
        if (handover === "closing")
            return ;

        open = false;
        if (handover === "opening" || !pillHidden)
            finish();

    }

    // The open window shows a pill exactly on top of the real one: start growing.
    function popupDrawn() {
        if (handover !== "opening")
            return ;

        handoverTimer.stop();
        handover = "";
        pillHidden = true;
        open = true;
    }

    // The shape has shrunk back to the pill: bring the real one back underneath.
    function shrunk() {
        if (open || !mapped || handover !== "")
            return ;

        handover = "closing";
        pillHidden = false;
        handoverTimer.restart();
        pillFrameNeeded();
    }

    function pillDrawn() {
        if (handover === "closing")
            finish();

    }

    function finish() {
        handoverTimer.stop();
        handover = "";
        mapped = false;
        pillHidden = false;
        takesFocus = false;
        menuOpen = false;
        focused = false;
        closed();
    }

    // The last activity is over while it was being shown.
    onActivityChanged: {
        if (page === "activity" && activity === "idle")
            close();

    }

    Timer {
        id: autoCloseTimer

        interval: island.activities.autoCloseMsFor(island.requestedActivity)
        onTriggered: {
            if (island.page === "activity")
                island.close();

        }
    }

    // Only needed if a window never draws, for example because its screen is off.
    Timer {
        id: handoverTimer

        interval: 600
        onTriggered: island.handover === "opening" ? island.popupDrawn() : island.pillDrawn()
    }
}
