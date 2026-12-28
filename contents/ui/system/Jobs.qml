import QtQuick
import org.kde.notificationmanager as NotificationManager
import "../TextUtils.js" as TextUtils

// The newest download, copy or other job that Plasma keeps track of.
Item {
    id: jobs

    required property NotificationCenter notifications

    readonly property bool active: runningCount > 0
    readonly property int runningCount: notifications.model.activeJobsCount
    readonly property int row: notifications.firstJob()
    readonly property var details: notifications.value(row, NotificationManager.Notifications.JobDetailsRole, null)

    readonly property string title: read("summary", NotificationManager.Notifications.SummaryRole) || i18n("Working")
    readonly property string subtitle: read("text", NotificationManager.Notifications.BodyRole) || appName
    readonly property string appName: read("applicationName", NotificationManager.Notifications.ApplicationNameRole)
    readonly property var icon: details?.applicationIconName || notifications.value(row, NotificationManager.Notifications.ApplicationIconNameRole, "") || read("desktopEntry", NotificationManager.Notifications.DesktopEntryRole) || "folder-download"
    // Of the file it writes, or of the folder if there are several.
    readonly property string fileName: nameIn(String(details?.descriptionUrl || details?.effectiveDestUrl || ""))
    // -1 while it is not known.
    readonly property int percentage: Math.max(-1, Math.min(100, details?.percentage ?? notifications.value(row, NotificationManager.Notifications.PercentageRole, -1)))
    readonly property bool suspended: (details?.state ?? notifications.value(row, NotificationManager.Notifications.JobStateRole, 0)) === NotificationManager.Notifications.JobStateSuspended
    readonly property bool canSuspend: details?.suspendable ?? notifications.value(row, NotificationManager.Notifications.SuspendableRole, false)
    readonly property bool canCancel: details?.killable ?? notifications.value(row, NotificationManager.Notifications.KillableRole, false)
    readonly property string statusText: {
        if (suspended)
            return i18n("Paused");
        if (!details)
            return "";
        if (details.speed > 0)
            return formatSize(details.speed) + "/s";
        if (details.totalBytes > 0)
            return i18n("%1 of %2", formatSize(details.processedBytes), formatSize(details.totalBytes));
        return appName;
    }

    signal started()

    // The details object first, since the model's own roles leave some things out.
    function read(property, role) {
        return TextUtils.cleanText(details?.[property] || notifications.value(row, role, ""));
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

    function toggleSuspended() {
        if (row < 0 || !canSuspend)
            return ;

        const index = notifications.model.index(row, 0);
        if (suspended)
            notifications.model.resumeJob(index);
        else
            notifications.model.suspendJob(index);
    }

    function cancel() {
        if (row >= 0 && canCancel)
            notifications.model.killJob(notifications.model.index(row, 0));

    }

    // Not for jobs that were already running when the island was loaded.
    property bool ready: false
    property int lastRunningCount: 0
    onRunningCountChanged: {
        // Later, when everything that depends on the count has been updated as well.
        if (ready && runningCount > lastRunningCount)
            Qt.callLater(started);

        lastRunningCount = runningCount;
    }
    Component.onCompleted: Qt.callLater(() => ready = true)
}
