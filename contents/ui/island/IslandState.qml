import QtQuick
import "../activities"
import "../placement"
import "../placement/IslandPlacement.js" as Placement
import "../theme"

// What the island shows and how it gets there.
//
// On screen the island is always one shape (IslandShape.qml), but the windows it is drawn in
// must fit it closely, or they would swallow clicks around it, and must not be resized while
// it moves, or it would flicker. So there are three windows: the closed island has its own,
// and there are two "stages" for everything else. To go somewhere that doesn't fit the
// window in front, another one opens with room for the whole movement. It shows exactly the
// same picture, takes over with its first frame, and only then the shape starts to move.
Item {
    id: island

    required property ActivityController activities
    required property IslandMover mover
    // Nothing opens now: the island is being moved, hidden, or not placed yet.
    property bool blocked: false
    readonly property size controlCenterSize: Qt.size(Theme.px(440), Theme.px(560))

    // ---- What it shows ----

    // "pill", "control", or the key of an activity.
    property string view: "pill"
    // Where it goes as soon as the next window is ready; "" if there is nothing to wait for.
    property string nextView: ""
    readonly property string goal: nextView || view
    readonly property bool open: goal !== "pill"
    // Opened by a click, so it stays until it is closed. Otherwise it closes by itself.
    property bool openedByUser: false
    property bool hovered: false

    // The activity in the pill and the pill's width. They change together with the shape, not
    // as soon as something happens.
    property string pillKey: "idle"
    property int pillWidth: 120
    readonly property rect pillRect: Qt.rect(mover.rest.x, mover.rest.y, pillWidth, Theme.pillHeight)
    readonly property string wantedKey: activities.currentKey
    readonly property int wantedWidth: activities.currentProvider?.pillWidth ?? pillWidth

    // How far a notification has been pushed aside, in pixels. What was pushed away stays there
    // until something else has taken its place.
    property real swipe: 0

    function settleSwipe() {
        const name = open ? view : pillKey;
        if (activities.isActive(name) || !activities.providerByKey(name))
            swipe = 0;
        else
            swipeTimer.restart();
    }

    Timer {
        id: swipeTimer

        interval: 1000
        onTriggered: island.swipe = 0
    }

    // ---- The windows ----

    // 0 is the closed island's own window, 1 and 2 are the stages.
    property int front: 0
    property int nextFront: 0
    // The closed island's window is coming back.
    property bool pillReturning: false
    readonly property bool pillShown: front === 0 || pillReturning
    readonly property var stages: [firstStage, secondStage]

    property bool takesFocus: false
    // Somebody is writing. Nothing may take the place of that.
    property bool typing: false

    // For something that opened by itself and turns out to need it.
    function takeKeyboard() {
        takesFocus = true;
        openedByUser = true;
    }

    property bool menuOpen: false

    // Asks for pillDrawn(), once that window shows the pill.
    signal pillFrameNeeded()
    signal closing()
    signal closed()

    component Stage: QtObject {
        property bool mapped: false
        property rect area: Qt.rect(0, 0, 1, 1)
        // What it can show besides the pill.
        property var views: []
        // Only the pill changes its width. Its own window still gets the clicks.
        readonly property bool onlyPill: views.length === 0

        // Asks for stageDrawn(), once the window shows the current picture.
        signal frameNeeded()
    }

    Stage {
        id: firstStage
    }

    Stage {
        id: secondStage
    }

    readonly property IslandShape shape: IslandShape {
        onSettled: island.arrived()
    }

    // ---- Opening and closing ----

    function rectOf(name) {
        if (name === "pill" || !mover.screen)
            return pillRect;

        const size = name === "control" ? controlCenterSize : activities.providerByKey(name).expandedSize;
        const room = Placement.area(mover.screen);
        const place = Placement.over(pillRect, Math.min(size.width, room.right - room.left), Math.min(size.height, room.bottom - room.top), mover.screen);
        return Qt.rect(place.x, place.y, place.width, place.height);
    }

    function go(name) {
        if (name === goal)
            return ;

        const views = [view, name].filter((entry, i, all) => entry !== "pill" && all.indexOf(entry) === i);
        const stage = front > 0 ? stages[front - 1] : null;
        if (!stage || !Placement.holds(stage.area, rectOf(name)) || !views.every((entry) => stage.views.includes(entry))) {
            changeStage(name, views);
            return ;
        }
        // It fits the window in front.
        if (nextFront > 0)
            stages[nextFront - 1].mapped = false;

        nextFront = 0;
        view = name;
        nextView = "";
        pillReturning = false;
        waitTimer.stop();
        arrive(name);
    }

    function changeStage(name, views) {
        if (front === 0 && nextFront === 0)
            shape.jumpTo(pillRect);

        const now = Placement.around(shape.target, Qt.rect(shape.left, shape.top, shape.width, shape.height), 0);
        const area = Placement.around(now, rectOf(name), shape.overshoot + 1);
        nextFront = front === 1 ? 2 : 1;
        nextView = name;
        const stage = stages[nextFront - 1];
        // It may be opening for something else already. Then it starts again: a window that has
        // to grow while it opens can end up with the size it had before.
        stage.mapped = false;
        stage.views = views;
        stage.area = Qt.rect(area.x, area.y, area.width, area.height);
        stage.mapped = true;
        waitTimer.restart();
        stage.frameNeeded();
    }

    // The new window shows the same picture as the old one, exactly on top of it.
    function stageDrawn(stage) {
        if (nextFront === 0 || stages[nextFront - 1] !== stage)
            return ;

        const old = front;
        const name = nextView;
        waitTimer.stop();
        front = nextFront;
        nextFront = 0;
        // In this order, so that the goal doesn't change.
        view = name;
        nextView = "";
        pillReturning = false;
        if (old > 0)
            stages[old - 1].mapped = false;

        arrive(name);
    }

    function arrive(name) {
        view = name;
        if (name === "pill")
            takePill();

        moveShape();
    }

    function moveShape() {
        const rect = rectOf(view);
        // It has become larger than the window was made for, for example because a longer
        // notification has come in the meantime.
        if (!Placement.holds(stages[front - 1].area, rect)) {
            changeStage(view, view === "pill" ? [] : [view]);
            return ;
        }
        shape.moveTo(rect, rect.height > shape.height || rect.width > shape.width);
    }

    function arrived() {
        if (front === 0 || nextFront !== 0)
            return ;

        if (view === "pill") {
            pillReturning = true;
            waitTimer.restart();
            pillFrameNeeded();
            return ;
        }
        // It has become smaller and would swallow clicks around it.
        const stage = stages[front - 1];
        const spare = 2 * (shape.overshoot + 1);
        if (stage.area.width > shape.target.width + spare || stage.area.height > shape.target.height + spare)
            changeStage(view, [view]);

    }

    // The closed island is back underneath.
    function pillDrawn() {
        if (pillReturning)
            finish();

    }

    function finish() {
        const wasOpen = takesFocus || front > 0 && !stages[front - 1].onlyPill;
        waitTimer.stop();
        view = "pill";
        nextView = "";
        front = 0;
        nextFront = 0;
        pillReturning = false;
        firstStage.mapped = false;
        secondStage.mapped = false;
        takesFocus = false;
        openedByUser = false;
        typing = false;
        interrupted = [];
        menuOpen = false;
        hovered = false;
        shape.jumpTo(pillRect);
        if (wasOpen)
            closed();

        Qt.callLater(updatePill);
    }

    function show(name, byUser) {
        if (blocked)
            return ;

        if (byUser) {
            interrupted = [];
            takesFocus = true;
            openedByUser = true;
        } else if (!open) {
            openedByUser = false;
        }
        go(name);
        autoCloseTimer.restart();
    }

    function showControlCenter() {
        show("control", true);
    }

    function toggleControlCenter() {
        if (goal === "control")
            close();
        else
            showControlCenter();
    }

    function close() {
        if (!open)
            return ;

        // The keyboard is given back once the window closes. Asking for it again while it is
        // still open, because of a quick second click, would confuse KWin.
        menuOpen = false;
        interrupted = [];
        closing();
        if (front === 0)
            finish();
        else
            go("pill");
    }

    // Without any movement, when the island has to be gone at once.
    function vanish() {
        if (front === 0 && nextFront === 0)
            return ;

        closing();
        finish();
    }

    // A click anywhere on the island that nothing else wanted. The first one acts at once. If
    // a second one follows, together they open the control center.
    property double lastClick: 0
    property string viewBeforeClick: ""

    function click() {
        const now = Date.now();
        if (now - lastClick < Qt.styleHints.mouseDoubleClickInterval) {
            lastClick = 0;
            if (viewBeforeClick !== "control")
                showControlCenter();

            return ;
        }
        lastClick = now;
        viewBeforeClick = goal;
        if (open)
            close();
        else if (activities.busy)
            show(activities.currentKey, true);
        else
            showControlCenter();
    }

    // Something has happened: show it for a moment, unless something more important is there.
    function announce(key) {
        if (!activities.isActive(key) || goal === "control" || typing)
            return ;

        if (open && activities.priorityOf(key) < activities.priorityOf(goal))
            autoCloseTimer.restart();
        else
            show(key, false);
    }

    // What is shown needs more or less room, for example for a longer notification.
    readonly property rect goalRect: rectOf(goal)
    onGoalRectChanged: Qt.callLater(fitShape)

    function fitShape() {
        if (front === 0 || nextFront > 0 || !open || shape.target === goalRect)
            return ;

        moveShape();
    }

    // What was open before something took its place for a moment, the last one at the end.
    property var interrupted: []

    function interrupt(key) {
        // Something that opened by itself has had its time, unless somebody else measures that.
        if (open && goal !== key && (openedByUser || activities.keepsTime(goal)))
            interrupted = interrupted.filter((name) => name !== goal).concat(goal);

    }

    // Something small has happened. The pill shows it by itself, so this only matters while
    // something else is open. Afterwards that comes back.
    function hint(key) {
        if (!open || goal === "control" || typing || !activities.isActive(key))
            return ;

        if (activities.priorityOf(goal) < activities.priorityOf(key))
            interrupt(key);

        announce(key);
    }

    // For what keeps its own time: it opens on top of whatever is there, and calls leave() when
    // it is over. Not before the island is receptive.
    readonly property bool receptive: !blocked && !typing && goal !== "control" && !(open && goal !== "notice" && activities.priorityOf(goal) >= 400)

    function present(key) {
        interrupt(key);
        show(key, false);
    }

    function leave(key) {
        if (goal === key)
            goBack();

    }

    // Opens something from the control center, which comes back afterwards.
    function look(key) {
        const before = open ? [goal] : [];
        show(key, true);
        interrupted = before;
    }

    // To what was there before. Returns whether there was something.
    function goBack() {
        const rest = interrupted.slice();
        let before = "";
        while (rest.length > 0 && before === "") {
            const name = rest.pop();
            if (name !== goal && (name === "control" || activities.isActive(name)))
                before = name;

        }
        if (before === "") {
            close();
            return false;
        }
        interrupted = rest;
        go(before);
        return true;
    }

    // What was shown is over.
    readonly property bool gone: goal !== "pill" && goal !== "control" && !activities.isActive(goal)
    onGoneChanged: {
        if (gone)
            Qt.callLater(leaveEnded);

    }

    function leaveEnded() {
        if (!gone)
            return ;

        if (interrupted.length > 0)
            goBack();
        else if (activities.busy && openedByUser)
            go(activities.currentKey);
        else
            close();
    }

    Timer {
        id: autoCloseTimer

        interval: island.activities.autoCloseMsOf(island.goal)
        // Not while the pointer is on it: somebody is reading, or aiming at a button.
        running: false
        onTriggered: {
            if (!island.openedByUser && island.goal !== "control" && !island.hovered && !island.activities.keepsTime(island.goal))
                island.goBack();

        }
    }

    onHoveredChanged: {
        if (!hovered && open && !openedByUser)
            autoCloseTimer.restart();

    }

    // ---- Out of sight while nothing is going on, if the user likes that ----

    property bool hidesWhenIdle: false
    // Something in the pill besides its activity, such as the microphone's dot.
    property bool hasMore: false
    readonly property bool mayHide: hidesWhenIdle && !activities.busy && !hasMore && !open && front === 0 && nextFront === 0 && !mover.lifted
    property bool hidden: false
    // From 0, out of sight, to 1.
    property real presence: 1

    onMayHideChanged: {
        if (mayHide) {
            hideTimer.restart();
        } else {
            hideTimer.stop();
            hidden = false;
        }
    }
    onHiddenChanged: {
        presenceAnimation.to = hidden ? 0 : 1;
        presenceAnimation.restart();
    }

    Timer {
        id: hideTimer

        interval: 1500
        onTriggered: island.hidden = true
    }

    NumberAnimation {
        id: presenceAnimation

        target: island
        property: "presence"
        duration: Theme.fadeInDuration
        easing.type: Easing.InOutQuad
    }

    // ---- The pill ----

    onWantedKeyChanged: Qt.callLater(updatePill)
    onWantedWidthChanged: Qt.callLater(updatePill)
    onBlockedChanged: {
        // Picked up while its width was changing: the copy that is dragged takes over.
        if (blocked && front > 0 && !open)
            finish();

        Qt.callLater(updatePill);
    }

    function takePill() {
        pillKey = wantedKey;
        pillWidth = wantedWidth;
    }

    // Another activity, or a longer text: the pill moves to its new width.
    function updatePill() {
        if (mover.lifted || pillKey === wantedKey && pillWidth === wantedWidth)
            return ;

        if (front > 0 && view === "pill" && nextFront === 0) {
            // On its way there already.
            takePill();
            pillReturning = false;
            moveShape();
        } else if (front > 0 || nextFront > 0) {
            // It will when the island closes.
            return ;
        } else if (blocked || !Theme.animated || presence < 0.5 || pillWidth === wantedWidth) {
            takePill();
            shape.jumpTo(pillRect);
        } else {
            const place = mover.restFor(wantedWidth);
            shape.jumpTo(pillRect);
            const area = Placement.around(pillRect, Qt.rect(place.x, place.y, wantedWidth, Theme.pillHeight), shape.overshoot + 1);
            nextFront = 1;
            nextView = "pill";
            firstStage.views = [];
            firstStage.area = Qt.rect(area.x, area.y, area.width, area.height);
            firstStage.mapped = true;
            waitTimer.restart();
            firstStage.frameNeeded();
        }
    }

    // Only needed if a window never draws, for example because its screen is off.
    Timer {
        id: waitTimer

        interval: 600
        onTriggered: {
            if (island.nextFront > 0)
                island.stageDrawn(island.stages[island.nextFront - 1]);
            else
                island.pillDrawn();
        }
    }
}
