import QtQuick
import "NotificationRules.js" as Rules

// Which notification the island shows. Each one gets its turn when it arrives and is then only
// in the list, except for a critical one: that stays in the pill until it is dismissed.
Item {
    id: turns

    required property var center
    property bool watching: true
    // Finished downloads and copies as well.
    property bool withJobs: true
    property int usualMs: 4000

    // ---- What the island is doing ----

    // It could show one now.
    property bool receptive: true
    // It does show one, and nobody keeps it open.
    property bool onScreen: false
    property bool held: false
    // The control center is open. What arrives now goes straight into the list.
    property bool listOpen: false
    // A window is full screen. Nothing ever opens over that, not even a critical one.
    property bool fullScreen: false
    property bool quiet: false

    // Asks the island to show key, and tells it that there is nothing more to show.
    signal opened()
    signal over()
    // For a screen reader.
    signal said(var parts)

    // ---- Which one ----

    property var queue: Rules.none()
    // Opened from the list or the pill, until it is closed.
    property string looked: ""
    // Critical ones that had their turn.
    property var urgent: []
    readonly property var pinned: {
        center.revision;
        return urgent.filter((key) => {
            const one = center.entryOf(key);
            return one && one.critical && !one.expired;
        });
    }
    readonly property string key: queue.now || looked || (pinned[0] ?? "")
    readonly property bool summing: queue.now === Rules.SUMMARY
    // What the user may not know about yet, apart from what is in the pill anyway.
    readonly property int unread: center.kept.filter((one) => center.isNew(one) && !pinned.includes(one.key)).length

    function isCritical(key) {
        return center.entryOf(key)?.critical ?? false;
    }

    // ---- The message that sums up several. It stays as it was while it fades out. ----

    property int summedCount: 0
    property string summedNames: ""
    // Why they weren't shown when they came, "" if they were just too many.
    property string summedReason: ""
    onQueueChanged: {
        if (queue.now !== Rules.SUMMARY)
            return ;

        const all = queue.summed.map((key) => center.entryOf(key)).filter((one) => one);
        const names = Rules.namesOf(all);
        summedCount = all.length;
        summedNames = names.length > 3 ? i18n("%1 and %2 more", names.slice(0, 2).join(", "), names.length - 2) : names.join(", ");
    }

    // ---- Taking turns ----

    // The keys of those that came while the island was away.
    property var missed: []
    property bool missedInQuiet: false

    function arrive(one) {
        if (one.job && !withJobs)
            return ;

        const rules = center.rules;
        if (!watching || !Rules.mayOpen(one, rules, quiet)) {
            // Plasma's own widget says by itself what came meanwhile.
            if (watching && quiet && center.inCharge && Rules.mayOpen(one, rules, false))
                miss(one, !fullScreen);

            return ;
        }
        center.welcome(one.key);
        if (listOpen) {
            center.endAll([one.key]);
            return ;
        }
        if (fullScreen) {
            miss(one, false);
            center.endAll([one.key]);
            return ;
        }
        const again = queue.now === one.key;
        queue = Rules.arrive(queue, one.key, one.critical, isCritical);
        if (again)
            begin();
        else
            schedule();
        pump();
    }

    function miss(one, inQuiet) {
        if (!missed.includes(one.key))
            missed = missed.concat(one.key);

        missedInQuiet = missedInQuiet || inQuiet;
    }

    // Starts the next turn if there is one and nobody else has it.
    function pump() {
        if (queue.now === "" && receptive && !fullScreen && !Rules.isOver(queue))
            advance();

    }

    function advance() {
        const before = queue.now;
        const done = before === Rules.SUMMARY ? queue.summed : [before];
        queue = receptive ? Rules.next(queue) : Object.assign({}, queue, { "now": "", "summed": before === Rules.SUMMARY ? [] : queue.summed });
        center.endAll(done);
        if (queue.now !== "")
            begin();
        else
            over();
    }

    property double since: 0

    function begin() {
        const one = center.entryOf(queue.now);
        if (one?.critical && !urgent.includes(one.key))
            urgent = [one.key].concat(urgent);

        since = Date.now();
        opened();
        schedule();
        const row = center.rowOf(queue.now);
        said(summing ? [summaryTitle, summaryText] : [center.appName(row), center.title(row), center.body(row)]);
    }

    readonly property string summaryTitle: i18np("%1 new notification", "%1 new notifications", summedCount)
    readonly property string summaryText: summedReason === "quiet" ? i18n("During Do not disturb") : summedReason === "fullscreen" ? i18n("While a window was full screen") : summedNames

    function lengthOf(key) {
        return key === Rules.SUMMARY ? usualMs : Rules.duration(center.timeoutOf(key), usualMs);
    }

    function schedule() {
        clock.stop();
        if (queue.now === "" || !onScreen || held)
            return ;

        const whole = lengthOf(queue.now);
        const length = queue.waiting.length > 0 || !summing && queue.summed.length > 0 ? Math.min(Rules.SHORT, whole) : whole;
        clock.interval = Math.max(50, length - (Date.now() - since));
        clock.start();
    }

    // From the start again once nobody holds it any more: it has just been read.
    readonly property bool runs: onScreen && !held
    onRunsChanged: {
        since = Date.now();
        schedule();
    }

    Timer {
        id: clock

        onTriggered: turns.advance()
    }

    // ---- What the user does ----

    // From the list: the whole text, the buttons, an answer.
    function look(key) {
        looked = key;
        center.touch(key);
    }

    // The island shows something else now, or nothing.
    function putAway() {
        looked = "";
        if (queue.now !== "")
            advance();

    }

    onReceptiveChanged: Qt.callLater(pump)
    onListOpenChanged: {
        if (!listOpen) {
            center.markRead();
            return ;
        }
        // They are all in there.
        const all = [queue.now].concat(queue.waiting, queue.summed);
        queue = Rules.none();
        center.endAll(all);
        missed = [];
        missedInQuiet = false;
    }

    // ---- Away and back ----

    onFullScreenChanged: {
        if (!fullScreen) {
            Qt.callLater(tellMissed);
            return ;
        }
        // The one being shown has been seen. The others come later.
        const shown = queue.now === Rules.SUMMARY ? queue.summed : [queue.now];
        const waiting = queue.waiting.concat(queue.summed).filter((key) => !shown.includes(key));
        const wasShowing = queue.now !== "";
        queue = Rules.none();
        waiting.forEach((key) => miss({ "key": key }, false));
        center.endAll(shown.concat(waiting));
        looked = "";
        if (wasShowing)
            over();

    }
    onQuietChanged: {
        if (!quiet)
            Qt.callLater(tellMissed);

    }

    function tellMissed() {
        if (quiet || fullScreen || missed.length === 0)
            return ;

        const kept = center.kept;
        const all = missed.filter((key) => kept.some((one) => one.key === key && center.isNew(one)));
        summedReason = missedInQuiet ? "quiet" : "fullscreen";
        missed = [];
        missedInQuiet = false;
        if (all.length === 0)
            return ;

        // A critical one still gets a turn of its own.
        all.filter(isCritical).reverse().forEach((key) => queue = Rules.arrive(queue, key, true, isCritical));
        queue = Object.assign({}, queue, { "summed": queue.summed.concat(all.filter((key) => !isCritical(key))) });
        pump();
    }

    Connections {
        function onArrived(one) {
            // Too many at once, unless it is still about those from before.
            if (turns.queue.summed.length === 0)
                turns.summedReason = "";

            turns.arrive(one);
        }

        function onRemoved() {
            const isThere = (key) => turns.center.rowOf(key) >= 0;
            const before = turns.queue;
            turns.urgent = turns.urgent.filter(isThere);
            if (!isThere(turns.looked))
                turns.looked = "";

            turns.queue = Rules.without(before, isThere);
            if (before.now === "" || turns.queue.now !== "")
                return ;

            // It was dismissed or answered during its turn.
            if (turns.receptive && !Rules.isOver(turns.queue))
                turns.advance();
            else
                turns.over();
        }

        target: turns.center
    }
}
