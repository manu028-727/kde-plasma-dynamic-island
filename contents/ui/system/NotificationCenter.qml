import QtQuick
import org.kde.notificationmanager as NotificationManager
import "../TextUtils.js" as TextUtils
import "../theme"

// Plasma's notifications and jobs. Both live in one model, newest first; rows of it are what
// the functions here take. Jobs.qml picks out the running job.
Item {
    id: center

    property int bodyCharacters: 240

    readonly property int count: rows(0).length
    // The one that arrived or was updated last.
    readonly property int latest: {
        const all = rows(0);
        // Whoever is being answered stays, whatever else comes in.
        const answered = heldId > 0 ? all.find((row) => idOf(row) === heldId) : undefined;
        return answered ?? all.reduce((best, row) => best < 0 || timeOf(row) > timeOf(best) ? row : best, -1);
    }
    property int heldId: 0
    // What has been typed so far, in case the island closes.
    property string draft: ""
    property int draftId: 0
    readonly property string statusText: count === 0 ? i18n("Quiet") : i18np("%1 notification", "%1 notifications", count)

    // The model is read through functions, which bindings can't see into. Reading this makes
    // them run again whenever it changes.
    property int revision: 0

    // A new one, or one that says something new.
    signal arrived()

    function idOf(row) {
        return value(row, NotificationManager.Notifications.IdRole, 0);
    }

    function timeOf(row) {
        const updated = value(row, NotificationManager.Notifications.UpdatedRole, null)?.getTime();
        return updated || (value(row, NotificationManager.Notifications.CreatedRole, null)?.getTime() ?? 0);
    }

    // What each of them says, by its number. Chats often put a new message into the old
    // notification. Without the digits, so that a progress in percent isn't news every time.
    property var texts: ({})

    function compareTexts() {
        const now = {};
        let changed = false;
        for (const row of rows(0)) {
            const id = idOf(row);
            now[id] = (title(row) + "\n" + body(row)).replace(/\d+/g, "");
            changed = changed || id in texts && texts[id] !== now[id] && !value(row, NotificationManager.Notifications.ExpiredRole, true);
        }
        texts = now;
        return changed;
    }

    Component.onCompleted: {
        compareTexts();
        keepButtons();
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

    // The newest notifications, at most limit of them, or all if it is 0.
    function rows(limit) {
        // Also read here, because value() is never reached while the model is empty.
        revision;
        const found = [];
        for (let row = 0; row < model.count && (limit <= 0 || found.length < limit); ++row) {
            if (typeOf(row) === NotificationManager.Notifications.NotificationType)
                found.push(row);

        }
        return found;
    }

    // The newest job that still runs, or else the newest one.
    function firstJob() {
        revision;
        let first = -1;
        for (let row = 0; row < model.count; ++row) {
            if (typeOf(row) !== NotificationManager.Notifications.JobType)
                continue;

            if (value(row, NotificationManager.Notifications.JobStateRole, NotificationManager.Notifications.JobStateStopped) !== NotificationManager.Notifications.JobStateStopped)
                return row;

            if (first < 0)
                first = row;

        }
        return first;
    }

    function appName(row) {
        return TextUtils.cleanText(value(row, NotificationManager.Notifications.ApplicationNameRole, "")) || TextUtils.cleanText(value(row, NotificationManager.Notifications.DesktopEntryRole, "")) || i18n("Notification");
    }

    function title(row) {
        return TextUtils.cleanText(value(row, NotificationManager.Notifications.SummaryRole, "")) || appName(row);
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

    // The picture that came with it, or the picture file it is about.
    function image(row) {
        const image = value(row, NotificationManager.Notifications.ImageRole, null);
        if (!isEmpty(image))
            return image;

        const urls = Array.from(value(row, NotificationManager.Notifications.UrlsRole, []));
        return urls.find((url) => /\.(avif|bmp|gif|heic|heif|jpe?g|png|svgz?|webp)$/i.test(String(url).split(/[?#]/)[0])) ?? null;
    }

    function isCritical(row) {
        return value(row, NotificationManager.Notifications.UrgencyRole, 0) === NotificationManager.Notifications.CriticalUrgency;
    }

    function accent(row) {
        const urgency = value(row, NotificationManager.Notifications.UrgencyRole, NotificationManager.Notifications.NormalUrgency);
        return urgency === NotificationManager.Notifications.CriticalUrgency ? Theme.coral : urgency === NotificationManager.Notifications.LowUrgency ? Theme.textMuted : Theme.sand;
    }

    function canOpen(row) {
        return value(row, NotificationManager.Notifications.HasDefaultActionRole, false);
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

    // Without a pop-up, for example with "Do not disturb", Plasma ends a notification after a
    // few minutes. One with buttons stays here, as it would after a pop-up.
    function keepButtons() {
        const brief = NotificationManager.Notifications.TransientRole;
        for (const row of rows(0)) {
            if ((actions(row).length > 0 || replyOf(row)) && !(brief !== undefined && value(row, brief, false)))
                model.stopTimeout(model.index(row, 0));

        }
    }

    function invoke(row, name) {
        if (name.length > 0)
            model.invokeAction(model.index(row, 0), name, afterwards(row));
        else
            model.invokeDefaultAction(model.index(row, 0), afterwards(row));
    }

    // What clicking the notification in Plasma would do.
    function open(row) {
        if (canOpen(row))
            invoke(row, "");

    }

    function isClosable(row) {
        return value(row, NotificationManager.Notifications.ClosableRole, true);
    }

    function close(row) {
        if (row >= 0 && row < model.count && isClosable(row))
            model.close(model.index(row, 0));

    }

    function clear() {
        rows(0).reverse().forEach((row) => close(row));
    }

    readonly property alias model: notificationModel

    NotificationManager.Notifications {
        id: notificationModel

        limit: 8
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
            center.revision++;
            center.compareTexts();
            center.keepButtons();
            for (let row = first; row <= last; ++row) {
                if (center.typeOf(row) === NotificationManager.Notifications.NotificationType) {
                    center.arrived();
                    return ;
                }
            }
        }

        function onRowsRemoved() {
            center.revision++;
        }

        function onDataChanged() {
            center.revision++;
            center.keepButtons();
            if (center.compareTexts())
                center.arrived();

        }

        function onModelReset() {
            center.revision++;
        }

        target: notificationModel
    }
}
