import QtQuick
import org.kde.notificationmanager as NotificationManager
import "../TextUtils.js" as TextUtils
import "../theme"
import "NotificationRules.js" as Rules

// Plasma's notifications and jobs. Both live in one model; rows of it are what
// most functions here take. A row moves when something new comes in, so whatever has to stay
// with one notification keeps its key. NotificationTurns.qml decides which of them opens the
// island, and Jobs.qml picks out the running job.
Item {
    id: center

    property int bodyCharacters: 240
    // What is set in Plasma's own settings.
    property var plasma: null
    // Nobody else ends the notifications and plays their sounds.
    property bool inCharge: false

    // What has been typed as an answer so far, in case the island closes.
    property string draft: ""
    property string draftKey: ""

    // The model is read through functions, which bindings can't see into. Reading this makes
    // them run again whenever it changes.
    property int revision: 0
    // The same, but not for every step of a running job.
    property int listRevision: 0

    // A new one, or one that says something new. Also a job that is done. See read().
    signal arrived(var one)
    signal removed()

    // ---- What there is ----

    // One entry for each row, so that a long list isn't read again and again.
    property var lines: []
    // The same entries by their keys.
    property var entries: ({})
    property bool started: false
    property bool batch: false

    readonly property var rules: {
        const list = (apps, services) => ({ "apps": Array.from(apps ?? []), "services": Array.from(services ?? []) });
        return {
            "popupsOff": list(plasma?.popupBlacklistedApplications, plasma?.popupBlacklistedServices),
            "historyOff": list(plasma?.historyBlacklistedApplications, plasma?.historyBlacklistedServices),
            "quietOff": list(plasma?.doNotDisturbPopupWhitelistedApplications, plasma?.doNotDisturbPopupWhitelistedServices),
            "lowPopups": plasma?.lowPriorityPopups ?? true,
            "lowHistory": plasma?.lowPriorityHistory ?? false,
            "criticalInQuiet": plasma?.criticalPopupsInDoNotDisturbMode ?? true
        };
    }

    // Those that stay until somebody dismisses them, newest first.
    readonly property var kept: {
        listRevision;
        return Rules.newestFirst(lines.filter((one) => one.key.length > 0 && !one.running && !one.canceled && Rules.isKept(one, rules)));
    }
    readonly property int count: kept.length

    // Whatever is newer than this, and hasn't been touched, is new to the user.
    property double readUntil: 0
    property var touched: []

    function isNew(one) {
        return one.time > readUntil && !touched.includes(one.key);
    }

    function touch(key) {
        if (key.length > 0 && !touched.includes(key))
            touched = touched.concat(key);

    }

    function markRead() {
        readUntil = Date.now();
        touched = [];
    }

    readonly property int fresh: kept.filter(isNew).length
    readonly property string freshText: i18ncp("notifications", "%1 new", "%1 new", fresh)
    // For where there is no room for the whole text.
    readonly property string statusShort: count === 0 ? "" : fresh > 0 ? freshText : String(count)
    readonly property string statusText: {
        if (count === 0)
            return i18n("Quiet");

        const all = i18np("%1 notification", "%1 notifications", count);
        return fresh > 0 && fresh < count ? i18nc("%1 is \"12 notifications\", %2 is \"3 new\"", "%1, %2", all, freshText) : all;
    }

    function read(row) {
        const type = typeOf(row);
        const isJob = type === NotificationManager.Notifications.JobType;
        if (!isJob && type !== NotificationManager.Notifications.NotificationType)
            return { "key": "" };

        const text = (role) => TextUtils.cleanText(value(row, role, ""));
        const running = isJob && value(row, NotificationManager.Notifications.JobStateRole, NotificationManager.Notifications.JobStateStopped) !== NotificationManager.Notifications.JobStateStopped;
        const urgency = value(row, NotificationManager.Notifications.UrgencyRole, NotificationManager.Notifications.NormalUrgency);
        const brief = NotificationManager.Notifications.TransientRole;
        const error = isJob ? value(row, NotificationManager.Notifications.JobErrorRole, 0) : 0;
        return {
            // Jobs are counted on their own.
            "key": (isJob ? "job" : "note") + value(row, NotificationManager.Notifications.IdRole, 0),
            "job": isJob,
            "running": running,
            // By the user, who knows.
            "canceled": error === 1,
            "failed": error > 1,
            "app": text(NotificationManager.Notifications.DesktopEntryRole),
            "service": text(NotificationManager.Notifications.NotifyRcNameRole),
            "name": appName(row),
            "critical": !isJob && urgency === NotificationManager.Notifications.CriticalUrgency,
            "low": !isJob && urgency === NotificationManager.Notifications.LowUrgency,
            "brief": brief !== undefined && value(row, brief, false),
            "duringQuiet": value(row, NotificationManager.Notifications.WasAddedDuringInhibitionRole, false),
            "expired": value(row, NotificationManager.Notifications.ExpiredRole, false),
            "time": timeOf(row),
            // Chats often put a new message into the old notification. Without the digits, so
            // that a progress in percent isn't news every time.
            "text": running ? "" : (title(row) + "\n" + body(row)).replace(/\d+/g, "")
        };
    }

    function isNews(before, now) {
        if (now.key.length === 0 || now.running || now.canceled)
            return false;

        return !before || before.running || before.text !== now.text && !now.expired;
    }

    function readInto(row) {
        lines[row] = read(row);
        entries[lines[row].key] = lines[row];
    }

    function readAgain(row) {
        const before = lines[row];
        readInto(row);
        keepButtons(row);
        return isNews(before, lines[row]) ? [lines[row]] : [];
    }

    function readAll() {
        const before = entries;
        const found = {};
        const all = [];
        for (let row = 0; row < model.count; ++row) {
            const one = read(row);
            all.push(one);
            found[one.key] = one;
        }
        // Only now, because whoever shows them looks at once.
        entries = found;
        lines = all;
        for (let row = 0; row < all.length; ++row)
            keepButtons(row);
        return all.filter((one) => isNews(before[one.key], one));
    }

    function changed() {
        listRevision++;
        revision++;
    }

    // Later: Plasma's list is still being put in order while it reports that something is gone, and
    // the others can't be read for a moment. The next notification would come up empty.
    function tellRemoved() {
        changed();
        removed();
    }

    function tell(news) {
        changed();
        news.forEach((one) => arrived(one));
    }

    Component.onCompleted: {
        readAll();
        // What was there before the island is old news.
        readUntil = Date.now();
        started = true;
        changed();
    }

    function rowOf(key) {
        revision;
        return key.length === 0 ? -1 : lines.findIndex((one) => one.key === key);
    }

    function entryOf(key) {
        revision;
        return key.length > 0 ? entries[key] ?? null : null;
    }

    function timeOf(row) {
        const updated = value(row, NotificationManager.Notifications.UpdatedRole, null)?.getTime();
        return updated || (value(row, NotificationManager.Notifications.CreatedRole, null)?.getTime() ?? 0);
    }

    // How long ago it came: "now", "5 min", then the time, the day, and in the end the date.
    function ageOf(row, now) {
        const at = timeOf(row);
        if (at <= 0)
            return "";

        const minutes = Math.floor((now.getTime() - at) / 60000);
        if (minutes < 1)
            return i18nc("a notification that has just come", "now");
        if (minutes < 60)
            return i18nc("minutes", "%1 min", minutes);

        const date = new Date(at);
        if (date.toDateString() === now.toDateString())
            return Qt.locale().toString(date, Qt.locale().timeFormat(Locale.ShortFormat));

        return minutes < 6 * 1440 ? Qt.locale().toString(date, "dddd") : date.toLocaleDateString(Qt.locale(), Locale.ShortFormat);
    }

    function timeoutOf(key) {
        return value(rowOf(key), NotificationManager.Notifications.TimeoutRole, -1);
    }

    function value(row, role, fallback) {
        revision;
        if (row < 0 || row >= model.count)
            return fallback;

        return model.data(model.index(row, 0), role) ?? fallback;
    }

    function typeOf(row) {
        return value(row, NotificationManager.Notifications.TypeRole, NotificationManager.Notifications.NoType);
    }

    // ---- What one of them says ----

    function appName(row) {
        return TextUtils.cleanText(value(row, NotificationManager.Notifications.ApplicationNameRole, "")) || TextUtils.cleanText(value(row, NotificationManager.Notifications.DesktopEntryRole, "")) || i18n("Notification");
    }

    function isJob(row) {
        return typeOf(row) === NotificationManager.Notifications.JobType;
    }

    function title(row) {
        const text = TextUtils.cleanText(value(row, NotificationManager.Notifications.SummaryRole, ""));
        if (!isJob(row))
            return text || appName(row);

        if (value(row, NotificationManager.Notifications.JobErrorRole, 0) > 1)
            return text ? i18nc("%1 is for example \"Copying\"", "%1 (failed)", text) : i18n("Failed");

        return text ? i18nc("%1 is for example \"Copying\"", "%1 (finished)", text) : i18n("Finished");
    }

    function body(row) {
        return TextUtils.truncate(TextUtils.plainText(value(row, NotificationManager.Notifications.BodyRole, "")), bodyCharacters);
    }

    function isEmpty(visual) {
        return visual === undefined || visual === null || typeof visual === "string" && visual.trim().length === 0;
    }

    // Scripts have no icon of their own, only the one they sent along.
    function appIcon(row) {
        const icon = value(row, NotificationManager.Notifications.ApplicationIconNameRole, "");
        if (!isEmpty(icon))
            return icon;

        const sent = value(row, NotificationManager.Notifications.IconNameRole, "");
        return TextUtils.cleanText(value(row, NotificationManager.Notifications.DesktopEntryRole, "")) || (isEmpty(sent) ? "notifications" : sent);
    }

    function icon(row) {
        const icon = value(row, NotificationManager.Notifications.IconNameRole, "");
        return isEmpty(icon) ? appIcon(row) : icon;
    }

    // The picture that came with it, or the picture file it is about. Nothing is fetched from
    // the Internet for it.
    function image(row) {
        const image = value(row, NotificationManager.Notifications.ImageRole, null);
        if (!isEmpty(image))
            return image;

        const urls = Array.from(value(row, NotificationManager.Notifications.UrlsRole, []));
        return urls.find((url) => /^file:/i.test(String(url)) && /\.(avif|bmp|gif|heic|heif|jpe?g|png|svgz?|webp)$/i.test(String(url).split(/[?#]/)[0])) ?? null;
    }

    function isCritical(row) {
        return value(row, NotificationManager.Notifications.UrgencyRole, 0) === NotificationManager.Notifications.CriticalUrgency;
    }

    function accent(row) {
        if (isJob(row))
            return value(row, NotificationManager.Notifications.JobErrorRole, 0) > 1 ? Theme.coral : Theme.mint;

        const urgency = value(row, NotificationManager.Notifications.UrgencyRole, NotificationManager.Notifications.NormalUrgency);
        return urgency === NotificationManager.Notifications.CriticalUrgency ? Theme.coral : urgency === NotificationManager.Notifications.LowUrgency ? Theme.textMuted : Theme.sand;
    }

    // What a finished job has written, or the folder if there are several files.
    function result(row) {
        if (!isJob(row) || value(row, NotificationManager.Notifications.JobErrorRole, 0) !== 0)
            return "";

        return String(detailsOf(lines[row]?.key ?? "")?.effectiveDestUrl ?? "");
    }

    function canOpen(row) {
        return isJob(row) ? result(row).length > 0 : value(row, NotificationManager.Notifications.HasDefaultActionRole, false);
    }

    // The buttons of a notification: { name, label }, where the empty name stands for opening
    // it. Plasma takes them away once the application isn't listening any more. "Expired" does
    // not mean that: since 6.4 it is only the pop-up that is over, and the buttons still work.
    function actions(row) {
        const labels = Array.from(value(row, NotificationManager.Notifications.ActionLabelsRole, []));
        const found = Array.from(value(row, NotificationManager.Notifications.ActionNamesRole, [])).map((name, i) => ({
            "name": name,
            "label": TextUtils.cleanText(labels[i] || name)
        }));
        if (canOpen(row))
            found.unshift({
                "name": "",
                "label": TextUtils.cleanText(value(row, NotificationManager.Notifications.DefaultActionLabelRole, "")) || i18n("Open")
            });

        return found;
    }

    // Some applications take an answer as well: { label, hint }, or null.
    function replyOf(row) {
        if (!value(row, NotificationManager.Notifications.HasReplyActionRole, false))
            return null;

        const text = (role) => TextUtils.cleanText(value(row, role, ""));
        return {
            "label": text(NotificationManager.Notifications.ReplyActionLabelRole) || i18n("Reply"),
            "hint": text(NotificationManager.Notifications.ReplyPlaceholderTextRole) || i18n("Your reply")
        };
    }

    function reply(row, text) {
        model.reply(model.index(row, 0), text, afterwards(row));
    }

    // A resident one stays until its application takes it back.
    function afterwards(row) {
        return value(row, NotificationManager.Notifications.ResidentRole, false) ? NotificationManager.Notifications.None : NotificationManager.Notifications.Close;
    }

    function hasButtons(row) {
        return actions(row).length > 0 || replyOf(row) !== null;
    }

    // Without a pop-up, for example with "Do not disturb", Plasma ends a notification after a
    // few minutes. One with buttons stays here, as it would after a pop-up.
    function keepButtons(row) {
        const one = lines[row];
        if (one.key.length > 0 && !one.job && !one.brief && hasButtons(row))
            model.stopTimeout(model.index(row, 0));

    }

    // ---- What Plasma's own pop-up does, if there is none ----

    property var introduced: []

    // It lets the application be chosen in Plasma's settings, and plays the sound it sent along.
    function welcome(key) {
        const row = rowOf(key);
        const one = lines[row];
        if (!inCharge || !one || one.job)
            return ;

        model.stopTimeout(model.index(row, 0));
        if (one.app.length > 0 && one.service.length === 0 && !introduced.includes(one.app) && typeof plasma?.registerKnownApplication === "function") {
            introduced.push(one.app);
            plasma.registerKnownApplication(one.app);
            plasma.save();
        }
        if (typeof model.playSoundHint === "function")
            model.playSoundHint(model.index(row, 0));

    }

    // It has been shown, and its application hears about that. With buttons it only counts as
    // shown, so that they still work in the list.
    function end(key) {
        const row = rowOf(key);
        const one = lines[row];
        // A critical one stays until somebody dismisses it.
        if (!inCharge || !one || one.job || one.critical || one.expired)
            return ;

        const index = model.index(row, 0);
        if (value(row, NotificationManager.Notifications.ResidentRole, false) || hasButtons(row) && !one.brief)
            model.setData(index, true, NotificationManager.Notifications.ExpiredRole);
        else
            model.expire(index);
    }

    function endAll(keys) {
        batch = true;
        keys.forEach((key) => end(key));
        batch = false;
        changed();
    }

    // ---- What can be done with one ----

    function invoke(row, name) {
        if (isJob(row)) {
            Qt.openUrlExternally(result(row));
            close(row);
            return ;
        }
        if (name.length > 0)
            model.invokeAction(model.index(row, 0), name, afterwards(row));
        else
            model.invokeDefaultAction(model.index(row, 0), afterwards(row));
    }

    // What clicking the notification in Plasma would do. If it has nothing to open, that is the
    // window of its application. Returns whether there was something.
    function open(row) {
        if (canOpen(row)) {
            invoke(row, "");
            return true;
        }
        if (!windows.activate(lines[row]?.app ?? ""))
            return false;

        if (!value(row, NotificationManager.Notifications.ResidentRole, false))
            close(row);

        return true;
    }

    function hasWindow(row) {
        return windows.has(lines[row]?.app ?? "");
    }

    function isClosable(row) {
        return value(row, NotificationManager.Notifications.ClosableRole, true);
    }

    function close(row) {
        if (row >= 0 && row < model.count && isClosable(row))
            model.close(model.index(row, 0));

    }

    // Several at once, without everything being worked out again after each.
    function closeAll(keys) {
        batch = true;
        keys.forEach((key) => close(rowOf(key)));
        batch = false;
        changed();
        removed();
    }

    AppWindows {
        id: windows
    }

    // ---- Plasma's model ----

    // Plasma's objects with the details of the jobs, by their keys.
    //
    // Never read them with model.data(): what a function returns belongs to JavaScript, which
    // deletes it when it isn't needed here any more. Plasma still has it in its list then, and
    // crashes. The property of a delegate leaves it alone.
    property var jobDetails: ({})

    function detailsOf(key) {
        return jobDetails[key] ?? null;
    }

    function collectDetails() {
        const found = {};
        for (let i = 0; i < jobEntries.count; ++i) {
            const entry = jobEntries.objectAt(i);
            if (entry)
                found["job" + entry.number] = entry.details;

        }
        jobDetails = found;
    }

    Instantiator {
        id: jobEntries

        model: NotificationManager.Notifications {
            showNotifications: false
            showJobs: true
            showExpired: true
            showDismissed: true
        }
        onObjectAdded: Qt.callLater(center.collectDetails)
        onObjectRemoved: Qt.callLater(center.collectDetails)

        delegate: QtObject {
            readonly property int number: model.notificationId ?? 0
            readonly property var details: model.jobDetails ?? null
        }
    }

    readonly property alias model: notificationModel

    NotificationManager.Notifications {
        id: notificationModel

        // All of them.
        limit: 0
        showNotifications: true
        showJobs: true
        // Keep what Plasma has already taken off the screen. close() still removes it.
        showExpired: true
        showDismissed: true
        sortMode: NotificationManager.Notifications.SortByDate
        sortOrder: Qt.DescendingOrder
        groupMode: NotificationManager.Notifications.GroupDisabled
    }

    Connections {
        function onRowsInserted(parent, first, last) {
            const news = [];
            for (let row = first; row <= last; ++row) {
                center.lines.splice(row, 0, null);
                center.readInto(row);
                center.keepButtons(row);
                if (center.isNews(null, center.lines[row]))
                    news.push(center.lines[row]);

            }
            center.tell(news);
        }

        function onRowsRemoved(parent, first, last) {
            center.lines.splice(first, last - first + 1).forEach((one) => delete center.entries[one.key]);
            if (center.batch)
                return ;

            center.changed();
            Qt.callLater(center.tellRemoved);
        }

        function onDataChanged(from, to) {
            let news = [];
            let progress = true;
            for (let row = from.row; row <= to.row; ++row) {
                const before = center.lines[row];
                news = news.concat(center.readAgain(row));
                progress = progress && before?.running && center.lines[row].running;
            }
            if (center.batch)
                return ;

            if (progress)
                center.revision++;
            else
                center.tell(news);
        }

        function onLayoutChanged() {
            center.tell(center.readAll());
        }

        function onRowsMoved() {
            center.tell(center.readAll());
        }

        function onModelReset() {
            center.tell(center.readAll());
            center.removed();
        }

        target: notificationModel
        enabled: center.started
    }
}
