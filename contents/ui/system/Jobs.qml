import QtQuick
import "JobProgress.js" as JobProgress

// The downloads, copies and other jobs that are running, the newest first.
Item {
    id: jobs

    required property NotificationCenter notifications

    property var keys: []
    property var all: []
    readonly property int count: all.length
    readonly property bool active: count > 0
    readonly property var newest: all[0] ?? null
    readonly property bool several: count > 1
    // The newest one, also for as long as its view fades out.
    readonly property Job latest: Job {
        center: jobs.notifications
        key: jobs.latestKey
    }
    property string latestKey: ""

    // Of the only one, or of all of them together.
    readonly property string title: several ? i18np("%1 transfer", "%1 transfers", count) : newest?.title ?? ""
    readonly property string subtitle: several ? all.map((job) => job.name).join(", ") : newest?.subtitle ?? ""
    readonly property string fileName: several ? "" : newest?.fileName ?? ""
    readonly property int percentage: several ? JobProgress.overall(all, done) : newest?.percentage ?? -1
    readonly property bool suspended: active && all.every((job) => job.suspended)
    // The sizes of those that have finished since the first of these began.
    property var done: []

    signal started()

    function toggleSuspended() {
        const on = !suspended;
        all.forEach((job) => job.setSuspended(on));
    }

    // Their keys end with a number that goes up. Plasma's own order is another one with 6.3.
    function newerFirst(one, other) {
        return Number(other.replace(/\D/g, "")) - Number(one.replace(/\D/g, ""));
    }

    function refresh() {
        const now = notifications.lines.filter((one) => one.running).map((one) => one.key).sort(newerFirst);
        if (now.join() === keys.join())
            return ;

        const ended = all.filter((job) => !now.includes(job.key) && isDone(job.key)).map((job) => job.total);
        const more = now.some((key) => !keys.includes(key));
        done = now.length > 0 ? done.concat(ended) : [];
        keys = now;
        if (ready && more)
            Qt.callLater(started);

    }

    // Neither cancelled nor failed.
    function isDone(key) {
        const one = notifications.entryOf(key);
        return one !== null && !one.running && !one.canceled && !one.failed;
    }

    function collect() {
        const found = [];
        for (let i = 0; i < entries.count; ++i) {
            if (entries.objectAt(i))
                found.push(entries.objectAt(i));

        }
        all = found;
        if (found.length > 0)
            latestKey = found[0].key;

    }

    // Not for jobs that were already running when the island was loaded.
    property bool ready: false

    Component.onCompleted: {
        refresh();
        ready = true;
    }

    Connections {
        function onListRevisionChanged() {
            jobs.refresh();
        }

        target: jobs.notifications
    }

    Instantiator {
        id: entries

        model: jobs.keys
        onObjectAdded: jobs.collect()
        onObjectRemoved: Qt.callLater(jobs.collect)

        delegate: Job {
            required property string modelData

            center: jobs.notifications
            key: modelData
        }
    }
}
