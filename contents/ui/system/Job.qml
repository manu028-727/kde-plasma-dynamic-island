import QtQuick
import org.kde.notificationmanager as NotificationManager
import "../TextUtils.js" as TextUtils

// One download, copy or other job that Plasma keeps track of.
QtObject {
    id: job

    required property NotificationCenter center
    required property string key
    readonly property int row: center.rowOf(key)
    readonly property var details: center.detailsOf(key)

    readonly property string title: read("summary", NotificationManager.Notifications.SummaryRole) || i18n("Working")
    readonly property string subtitle: read("text", NotificationManager.Notifications.BodyRole) || appName
    readonly property string appName: read("applicationName", NotificationManager.Notifications.ApplicationNameRole)
    readonly property var icon: details?.applicationIconName || center.value(row, NotificationManager.Notifications.ApplicationIconNameRole, "") || read("desktopEntry", NotificationManager.Notifications.DesktopEntryRole) || "folder-download"
    // What to call it among several.
    readonly property string name: fileName || (subtitle !== appName ? subtitle : "") || title
    // Of the file it writes, or of the folder if there are several.
    readonly property string fileName: {
        // It is only known a moment after the job has begun, and doesn't say so by itself.
        center.revision;
        return nameIn(String(details?.descriptionUrl || details?.effectiveDestUrl || ""));
    }
    // -1 while it is not known.
    readonly property int percentage: Math.max(-1, Math.min(100, details?.percentage ?? center.value(row, NotificationManager.Notifications.PercentageRole, -1)))
    // In bytes, 0 while they are not known.
    readonly property double total: details?.totalBytes ?? 0
    readonly property double processed: details?.processedBytes ?? 0
    readonly property bool suspended: (details?.state ?? center.value(row, NotificationManager.Notifications.JobStateRole, 0)) === NotificationManager.Notifications.JobStateSuspended
    readonly property bool canSuspend: details?.suspendable ?? center.value(row, NotificationManager.Notifications.SuspendableRole, false)
    readonly property bool canCancel: details?.killable ?? center.value(row, NotificationManager.Notifications.KillableRole, false)
    readonly property string statusText: {
        if (suspended)
            return i18n("Paused");
        if (!details)
            return "";
        if (details.speed > 0)
            return formatSize(details.speed) + "/s";
        if (total > 0)
            return i18n("%1 of %2", formatSize(processed), formatSize(total));
        return appName;
    }

    // The details object first, since the model's own roles leave some things out.
    function read(property, role) {
        return TextUtils.cleanText(details?.[property] || center.value(row, role, ""));
    }

    function nameIn(url) {
        const name = url.replace(/\/+$/, "").split("/").pop();
        try {
            return decodeURIComponent(name);
        } catch (error) {
            // Not every file name is valid text.
            return name;
        }
    }

    function formatSize(bytes) {
        const units = ["B", "KiB", "MiB", "GiB", "TiB"];
        let value = Math.max(0, bytes);
        let unit = 0;
        while (value >= 1024 && unit < units.length - 1) {
            value /= 1024;
            unit++;
        }
        return value.toFixed(unit === 0 || value >= 100 ? 0 : value >= 10 ? 1 : 2) + " " + units[unit];
    }

    function setSuspended(on) {
        if (row < 0 || !canSuspend || suspended === on)
            return ;

        const index = center.model.index(row, 0);
        if (on)
            center.model.suspendJob(index);
        else
            center.model.resumeJob(index);
    }

    function cancel() {
        if (row >= 0 && canCancel)
            center.model.killJob(center.model.index(row, 0));

    }
}
