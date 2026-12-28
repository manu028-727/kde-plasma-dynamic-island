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
    readonly property int latest: rows(1)[0] ?? -1
    readonly property string statusText: count === 0 ? i18n("Quiet") : i18np("%1 notification", "%1 notifications", count)

    // The model is read through functions, which bindings can't see into. Reading this makes
    // them run again whenever it changes.
    property int revision: 0

    signal arrived()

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

    function firstJob() {
        revision;
        for (let row = 0; row < model.count; ++row) {
            if (typeOf(row) === NotificationManager.Notifications.JobType)
                return row;

        }
        return -1;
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

    function appIcon(row) {
        const icon = value(row, NotificationManager.Notifications.ApplicationIconNameRole, "");
        return isEmpty(icon) ? TextUtils.cleanText(value(row, NotificationManager.Notifications.DesktopEntryRole, "")) || "notifications" : icon;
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
        return !value(row, NotificationManager.Notifications.ExpiredRole, true) && value(row, NotificationManager.Notifications.HasDefaultActionRole, false);
    }

    // The buttons of a notification: { name, label }, where the empty name stands for opening
    // it. Plasma takes them away when it moves the notification to the history, because the
    // application isn't listening any more.
    function actions(row) {
        if (value(row, NotificationManager.Notifications.ExpiredRole, true))
            return [];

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

    function invoke(row, name) {
        // A resident one stays until its application takes it back.
        const then = value(row, NotificationManager.Notifications.ResidentRole, false) ? NotificationManager.Notifications.None : NotificationManager.Notifications.Close;
        if (name.length > 0)
            model.invokeAction(model.index(row, 0), name, then);
        else
            model.invokeDefaultAction(model.index(row, 0), then);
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
        }

        function onModelReset() {
            center.revision++;
        }

        target: notificationModel
    }
}
