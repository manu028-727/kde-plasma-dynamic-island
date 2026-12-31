import QtQuick

// A countdown: one for working without interruptions and for the break after it, or a plain one
// for anything else.
Item {
    id: timer

    property int focusMinutes: 25
    property int breakMinutes: 5
    // As it was saved, so it goes on after a restart.
    property string savedText: ""
    // How many views show the seconds right now.
    property int watchers: 0

    // "focus", "break" or "plain"
    property string kind: "focus"
    // It is only ever the plain one.
    property bool plain: false
    // "" if there is none, else "running", "paused" or "over".
    property string phase: ""
    readonly property bool active: phase !== ""
    readonly property bool running: phase === "running"
    readonly property bool paused: phase === "paused"
    readonly property bool over: phase === "over"

    // In milliseconds.
    property double length: 0
    property double endsAt: 0
    property double pausedWith: 0
    property double now: Date.now()
    readonly property double remaining: running ? Math.max(0, endsAt - now) : paused ? pausedWith : 0
    // Goes down from 1 to 0.
    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, remaining / length)) : 0
    readonly property bool lastMinute: running && remaining < 60000
    readonly property string leftText: over ? i18n("Time is up") : lastMinute ? clock(remaining) : i18np("%1 min", "%1 min", Math.ceil(remaining / 60000))
    readonly property int lengthMinutes: Math.max(1, Math.round(length / 60000))
    readonly property string title: kind === "plain" ? over ? i18n("Time is up") : i18n("Timer") : kind === "break" ? over ? i18n("Break is over") : i18n("Break") : over ? i18n("Time is up") : i18n("Focus")
    readonly property string detail: {
        if (over && kind === "plain")
            return i18np("%1 minute is over", "%1 minutes are over", lengthMinutes);
        if (over)
            return kind === "break" ? i18n("Ready for the next round?") : i18n("Take a break?");
        if (paused)
            return i18n("Paused");
        return i18n("Ends at %1", Qt.locale().toString(new Date(endsAt), Qt.locale().timeFormat(Locale.ShortFormat)));
    }

    signal finished()
    signal saveRequested(string text)

    function clock(milliseconds) {
        const seconds = Math.ceil(milliseconds / 1000);
        return Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0");
    }

    function start(which) {
        kind = which;
        begin(which === "break" ? breakMinutes : focusMinutes);
    }

    function startPlain(minutes) {
        kind = "plain";
        begin(Math.max(1, Math.min(1440, Math.round(minutes))));
    }

    function begin(minutes) {
        length = minutes * 60000;
        now = Date.now();
        endsAt = now + length;
        phase = "running";
        save();
    }

    function stop() {
        phase = "";
        save();
    }

    function togglePause() {
        now = Date.now();
        if (running) {
            pausedWith = remaining;
            phase = "paused";
        } else if (paused) {
            endsAt = now + pausedWith;
            phase = "running";
        }
        save();
    }

    function addMinutes(minutes) {
        if (length + minutes * 60000 > longest)
            return ;

        length += minutes * 60000;
        if (paused)
            pausedWith += minutes * 60000;
        else
            endsAt += minutes * 60000;
        save();
    }

    function finish() {
        phase = "over";
        save();
        finished();
    }

    function save() {
        saveRequested(active ? JSON.stringify({
            "kind": kind,
            "state": phase,
            "length": length,
            "endsAt": endsAt,
            "left": pausedWith
        }) : "");
    }

    // A day, and as much again for the minutes that were added.
    readonly property double longest: 2 * 86400000

    Component.onCompleted: {
        let saved = null;
        try {
            saved = JSON.parse(savedText || "null");
        } catch (e) {
        }
        if (!saved || !["running", "paused", "over"].includes(saved.state) || !(saved.length > 0 && saved.length <= longest) || !(saved.endsAt > 0))
            return ;

        // Nobody wants to hear about yesterday's.
        if (saved.state !== "paused" && Date.now() - saved.endsAt > 3600000) {
            saveRequested("");
            return ;
        }
        kind = plain ? "plain" : saved.kind === "break" ? "break" : "focus";
        length = saved.length;
        // Never more than all of it, also if the clock has been set back meanwhile.
        now = Date.now();
        endsAt = Math.min(saved.endsAt, now + saved.length);
        pausedWith = Math.max(0, Math.min(saved.length, saved.left || 0));
        phase = saved.state;
    }

    // Once a second while somebody watches or it is nearly over, else just often enough for
    // the ring. The computer may have slept in between, so the clock is what counts.
    Timer {
        interval: Math.max(20, Math.min(timer.watchers > 0 || timer.remaining < 65000 ? 1000 : 5000, timer.remaining))
        repeat: true
        running: timer.running
        triggeredOnStart: true
        onTriggered: {
            timer.now = Date.now();
            if (timer.remaining <= 0)
                timer.finish();

        }
    }
}
