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
//
// When two things go on, a bubble is next to that shape. It sticks to its edge, so it moves
// along by itself. At rest it has a window of its own, or the gap would swallow clicks, too.
// Whenever it moves, comes out or goes back in, the stage draws it.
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
    property bool bubbleHovered: false

    // The activity in the pill and the pill's width. They change together with the shape, not
    // as soon as something happens.
    property string pillKey: "idle"
    property int pillWidth: 120
    readonly property rect pillRect: Qt.rect(mover.rest.x, mover.rest.y, pillWidth, Theme.pillHeight)
    readonly property string wantedKey: activities.currentKey
    readonly property int wantedWidth: activities.currentProvider?.pillWidth ?? pillWidth

    // ---- The bubble ----

    // What is in it now. It keeps that until it is back inside.
    property string bubbleKey: ""
    readonly property BubbleMotion bubble: BubbleMotion {
        onSettled: island.arrived()
    }
    // The side it is on if there is room.
    property string preferredSide: "right"
    readonly property int bubbleSize: Theme.pillHeight
    readonly property string bubbleSide: mover.screen ? Placement.bubbleSide(pillRect, bubbleSize, Theme.bubbleGap, mover.screen, preferredSide) : ""
    // Where it is at rest, next to what is shown.
    readonly property rect bubbleRect: bubbleRectFor(rectOf(view), 1)
    // What should be in it, and whether that is what is.
    readonly property string wantedBubble: companionOf(goal)
    readonly property bool bubbleIsRight: bubble.out === (wantedBubble !== "") && (!bubble.out || bubbleKey === wantedBubble)
    // Its own window has it. While that is coming back, both do.
    property bool bubbleReturning: false
    readonly property bool bubbleShown: bubbleKey !== "" && bubble.out && (front === 0 || !stages[front - 1].bubble || bubbleReturning)
    property bool pillBack: false
    property bool bubbleBack: false

    // Next to an open view it is the other one of the two. The control center has everything.
    function companionOf(name) {
        if (name === "control" || bubbleSide === "")
            return "";

        return name === activities.bubbleKey ? activities.partnerKey : activities.bubbleKey;
    }

    function bubbleRectFor(rect, apart) {
        const place = Placement.bubblePlace(rect, bubbleSize, Theme.bubbleGap, bubbleSide, mover.inTopHalf, apart);
        return Qt.rect(place.x, place.y, place.width, place.height);
    }

    function currentRect() {
        return Qt.rect(shape.left, shape.top, shape.width, shape.height);
    }

    // Whether the bubble is somewhere else when the shape is there.
    function bubbleMoves(name, rect) {
        const comes = companionOf(name) !== "";
        if (!comes && !bubble.out && bubble.apart === 0)
            return false;

        return comes !== bubble.out || bubble.moving || bubbleRectFor(rect, 1) !== bubbleRectFor(currentRect(), 1);
    }

    onWantedBubbleChanged: Qt.callLater(updateBubble)

    function updateBubble() {
        if (bubbleIsRight || mover.lifted)
            return ;

        if (view === "pill" && nextFront === 0) {
            updatePill();
            return ;
        }
        // On its way. It looks again when it arrives.
        if (nextFront > 0 || shape.moving || bubble.moving || !open)
            return ;

        if (bubble.out && wantedBubble !== "")
            bubbleKey = wantedBubble;
        else
            changeStage(view, [view]);
    }

    // Without a movement.
    function takeBubble() {
        bubbleKey = wantedBubble;
        bubble.jumpTo(wantedBubble !== "");
    }

    // The bubble's own window shows it.
    function bubbleDrawn() {
        if (!bubbleReturning)
            return ;

        bubbleBack = true;
        handOver();
    }

    // Once every window that takes over has its picture.
    function handOver() {
        if (bubbleReturning && !bubbleBack)
            return ;

        if (view !== "pill")
            fitStage();
        else if (pillBack)
            finish();
    }

    // How far a notification has been pushed aside, in pixels. What was pushed away stays there
    // until something else has taken its place.
    property real swipe: 0

    // What was pushed away, until that is settled.
    property string swipedKey: ""
    property string swipedBefore: ""
    readonly property string swipedText: {
        const provider = swipedKey === "" ? null : activities.providerByKey(swipedKey);
        return provider ? [provider.active, provider.title, provider.subtitle].join("\n") : "";
    }

    onSwipedTextChanged: Qt.callLater(followSwipe)

    function settleSwipe() {
        swipedKey = open ? view : pillKey;
        swipedBefore = swipedText;
        // It may take a moment until it is really gone.
        swipeTimer.interval = activities.isActive(swipedKey) ? 500 : 1000;
        swipeTimer.restart();
    }

    // The next one has come, or it is over. Then it stays away while the island closes.
    function followSwipe() {
        if (swipedKey === "" || swipedText === swipedBefore)
            return ;

        if (activities.isActive(swipedKey)) {
            endSwipe();
        } else {
            swipeTimer.interval = 1000;
            swipeTimer.restart();
        }
    }

    function endSwipe() {
        swipeTimer.stop();
        swipedKey = "";
        swipe = 0;
    }

    Timer {
        id: swipeTimer

        onTriggered: island.endSwipe()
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
    // Something is held over it or was dropped on it, and is on its way to a device.
    property bool receiving: false
    readonly property bool occupied: typing || receiving

    // For something that opened by itself and turns out to need it.
    function takeKeyboard() {
        takesFocus = true;
        openedByUser = true;
    }

    property bool menuOpen: false

    // Asks for pillDrawn(), once that window shows the pill, and for bubbleDrawn().
    signal pillFrameNeeded()
    signal bubbleFrameNeeded()
    signal closing()
    signal closed()

    component Stage: QtObject {
        property bool mapped: false
        property rect area: Qt.rect(0, 0, 1, 1)
        // What it can show besides the pill.
        property var views: []
        // Something in it comes back in a moment. It stays when the window closes, so that it is
        // still as it was then, and doesn't have to be built again.
        readonly property bool kept: views.some((name) => island.interrupted.includes(name))
        // Only the pill changes its width. Its own window still gets the clicks.
        readonly property bool onlyPill: views.length === 0
        // It has room for the bubble and draws it.
        property bool bubble: false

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
        const place = Placement.over(pillRect, Math.min(size.width, room.right - room.left), Math.min(size.height, room.bottom - room.top), mover.screen, companionOf(name) !== "" ? bubbleSide : "", bubbleSize + Theme.bubbleGap);
        return Qt.rect(place.x, place.y, place.width, place.height);
    }

    // Whether a stage has room for going there.
    function hasRoom(stage, name, rect) {
        return Placement.holds(stage.area, rect) && (!bubbleMoves(name, rect) || stage.bubble && Placement.holds(stage.area, bubbleRectFor(rect, companionOf(name) !== "" ? 1 : 0)));
    }

    // Opens a stage for the way from here to there.
    function prepareStage(number, name, views, rect) {
        const now = Placement.around(shape.target, currentRect(), 0);
        const stage = stages[number - 1];
        let area = Placement.around(now, rect, shape.overshoot + 1);
        const withBubble = bubbleMoves(name, rect);
        if (withBubble) {
            const from = bubbleRectFor(currentRect(), bubble.apart);
            area = Placement.union(area, Placement.around(from, bubbleRectFor(rect, companionOf(name) !== "" ? 1 : 0), shape.overshoot + 1));
        }
        nextFront = number;
        nextView = name;
        // It may be opening for something else already. Then it starts again: a window that has
        // to grow while it opens can end up with the size it had before.
        stage.mapped = false;
        stage.views = views;
        stage.bubble = withBubble;
        stage.area = Qt.rect(area.x, area.y, area.width, area.height);
        stage.mapped = true;
        waitTimer.restart();
        stage.frameNeeded();
    }

    function go(name) {
        if (name === goal)
            return ;

        const views = [view, name].filter((entry, i, all) => entry !== "pill" && all.indexOf(entry) === i);
        const stage = front > 0 ? stages[front - 1] : null;
        if (!stage || stage.onlyPill || !hasRoom(stage, name, rectOf(name))) {
            changeStage(name, views);
            return ;
        }
        // It fits the window in front, so it can start at once.
        const more = views.filter((entry) => !stage.views.includes(entry));
        if (more.length > 0)
            stage.views = stage.views.concat(more);

        if (nextFront > 0)
            stages[nextFront - 1].mapped = false;

        nextFront = 0;
        setContentDelay(name);
        view = name;
        nextView = "";
        pillReturning = false;
        bubbleReturning = false;
        waitTimer.stop();
        arrive(name);
    }

    function changeStage(name, views) {
        if (front === 0 && nextFront === 0)
            shape.jumpTo(pillRect);

        prepareStage(front === 1 ? 2 : 1, name, views, rectOf(name));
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
        setContentDelay(name);
        // In this order, so that the goal doesn't change.
        view = name;
        nextView = "";
        pillReturning = false;
        bubbleReturning = false;
        if (old > 0)
            stages[old - 1].mapped = false;

        arrive(name);
    }

    // How long the next content waits before it appears, in milliseconds. While the island grows,
    // that is until there is room for most of it.
    property int contentDelay: 0

    function setContentDelay(name) {
        const rect = rectOf(name);
        const wider = Math.max(rect.width - shape.width, rect.height - shape.height);
        contentDelay = name !== "pill" && wider > 0 ? 340 * Theme.swingFor(wider, true) * Theme.speed : 0.6 * Theme.fadeOutDuration;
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
        if (!hasRoom(stages[front - 1], view, rect)) {
            changeStage(view, view === "pill" ? [] : [view]);
            return ;
        }
        if (wantedBubble !== "")
            bubbleKey = wantedBubble;

        const far = Math.max(Math.abs(rect.width - shape.width), Math.abs(rect.height - shape.height));
        shape.cornerTarget = view === "control" ? Theme.radiusControlCenter : Theme.radiusActivity;
        shape.moveTo(rect, rect.height > shape.height || rect.width > shape.width);
        // It leaves once the island has almost arrived.
        bubble.moveTo(wantedBubble !== "", far > Theme.bubbleGap ? 700 * shape.swing * Theme.speed : 0);
    }

    function arrived() {
        if (front === 0 || nextFront !== 0 || shape.moving || bubble.moving)
            return ;

        if (!bubble.out)
            bubbleKey = "";

        const stage = stages[front - 1];
        pillReturning = view === "pill";
        bubbleReturning = stage.bubble && bubble.out;
        pillBack = false;
        bubbleBack = false;
        if (!pillReturning && !bubbleReturning) {
            fitStage();
            return ;
        }
        waitTimer.restart();
        if (pillReturning)
            pillFrameNeeded();

        if (bubbleReturning)
            bubbleFrameNeeded();

    }

    // It has become smaller, or the bubble has its own window now. This one would swallow the
    // clicks around it.
    function fitStage() {
        const stage = stages[front - 1];
        const spare = 2 * (shape.overshoot + 1);
        if (stage.bubble || stage.area.width > shape.target.width + spare || stage.area.height > shape.target.height + spare)
            changeStage(view, [view]);
        else
            Qt.callLater(updateBubble);
    }

    // The closed island is back underneath.
    function pillDrawn() {
        if (!pillReturning)
            return ;

        pillBack = true;
        handOver();
    }

    function finish() {
        const wasOpen = takesFocus || front > 0 && !stages[front - 1].onlyPill;
        waitTimer.stop();
        view = "pill";
        nextView = "";
        front = 0;
        nextFront = 0;
        pillReturning = false;
        bubbleReturning = false;
        firstStage.mapped = false;
        secondStage.mapped = false;
        takesFocus = false;
        openedByUser = false;
        typing = false;
        interrupted = [];
        menuOpen = false;
        hovered = false;
        bubbleHovered = false;
        shape.jumpTo(pillRect);
        if (blocked)
            takeBubble();
        else
            bubble.jumpTo(bubble.out);
        if (!bubble.out)
            bubbleKey = "";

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

    // On the bubble: what is in it opens, and what was open goes in there.
    function clickBubble() {
        if (bubbleKey !== "" && activities.isActive(bubbleKey))
            show(bubbleKey, true);

    }

    // Out of the way, until it has something new.
    function pushBubbleAway() {
        activities.hiddenKey = bubbleKey;
        if (open)
            close();

    }

    // Something has happened: show it for a moment, unless something more important is there.
    function announce(key) {
        if (activities.hiddenKey === key)
            activities.hiddenKey = "";

        if (!activities.isActive(key) || goal === "control" || occupied)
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
        if (!open || goal === "control" || occupied || !activities.isActive(key))
            return ;

        if (activities.priorityOf(goal) < activities.priorityOf(key))
            interrupt(key);

        announce(key);
    }

    // For what keeps its own time: it opens on top of whatever is there, and calls leave() when
    // it is over. Not before the island is receptive.
    readonly property bool receptive: !blocked && !occupied && goal !== "control" && !(open && goal !== "notice" && activities.priorityOf(goal) >= 400)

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
        // In this order: until its window is open again, it stays because of that list.
        go(before);
        interrupted = rest;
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
            if (!island.openedByUser && island.goal !== "control" && !island.hovered && !island.bubbleHovered && !island.activities.keepsTime(island.goal))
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
        if (mover.lifted || pillKey === wantedKey && pillWidth === wantedWidth && bubbleIsRight)
            return ;

        if (front > 0 && view === "pill" && nextFront === 0) {
            // On its way there already.
            takePill();
            pillReturning = false;
            bubbleReturning = false;
            moveShape();
        } else if (front > 0 || nextFront > 0) {
            // It will when the island closes.
            return ;
        } else if (blocked || !Theme.animated || presence < 0.5 || pillWidth === wantedWidth && bubble.out === (wantedBubble !== "")) {
            takePill();
            takeBubble();
            shape.jumpTo(pillRect);
        } else {
            const place = mover.restFor(wantedWidth);
            shape.jumpTo(pillRect);
            prepareStage(1, "pill", [], Qt.rect(place.x, place.y, wantedWidth, Theme.pillHeight));
        }
    }

    // Only needed if a window never draws, for example because its screen is off.
    Timer {
        id: waitTimer

        interval: 600
        onTriggered: {
            if (island.nextFront > 0) {
                island.stageDrawn(island.stages[island.nextFront - 1]);
                return ;
            }
            island.bubbleBack = true;
            if (island.pillReturning)
                island.pillDrawn();
            else if (island.bubbleReturning)
                island.handOver();

        }
    }
}
