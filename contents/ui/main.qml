import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.plasmoid
import org.kde.plasma.private.battery
import org.kde.plasma.private.batterymonitor
import org.kde.plasma.private.brightnesscontrolplugin as Brightness
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.private.volume
import org.kde.plasma.workspace.keyboardlayout as KeyboardLayout
import "controlcenter"
import "controlcenter/ModuleRegistry.js" as ModuleRegistry
import "controlcenter/NetworkState.js" as NetworkState
import "TextUtils.js" as TextUtils
import "activities" as Activities
import "placement"
import "placement/IslandPlacement.js" as Placement
import "windows"

PlasmoidItem {
    id: root

    readonly property var rawPlayer: mprisModel.currentPlayer
    readonly property var player: {
        mediaPlayerRevision;
        return bestMediaPlayer();
    }
    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property bool isPlaying: hasPlayer && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property bool hasJobs: notifications.activeJobsCount > 0
    readonly property bool hasNotifications: notificationCount() > 0
    readonly property bool mediaActivityEnabled: Plasmoid.configuration.mediaActivityEnabled !== false
    readonly property bool notificationActivityEnabled: Plasmoid.configuration.notificationActivityEnabled !== false
    readonly property bool jobActivityEnabled: Plasmoid.configuration.jobActivityEnabled !== false
    readonly property bool keyboardLayoutActivityEnabled: Plasmoid.configuration.keyboardLayoutActivityEnabled !== false
    readonly property bool notificationImagesEnabled: Plasmoid.configuration.notificationShowImages !== false
    readonly property int notificationBodyCharacters: Math.max(40, Math.min(1000, Math.round(finiteNumber(Plasmoid.configuration.notificationBodyCharacterLimit, 240))))
    readonly property int notificationBodyLines: Math.max(1, Math.min(6, Math.round(finiteNumber(Plasmoid.configuration.notificationBodyLineLimit, 3))))
    readonly property int notificationPopupDurationMs: Math.max(2000, Math.min(15000, Math.round(finiteNumber(Plasmoid.configuration.notificationPopupDurationSeconds, 4)) * 1000))
    readonly property int ongoingPopupDurationMs: Math.max(2000, Math.min(15000, Math.round(finiteNumber(Plasmoid.configuration.ongoingPopupDurationSeconds, 3)) * 1000))
    readonly property var keyboardLayoutNames: keyboardLayout.layoutsList.length > keyboardLayout.layout ? keyboardLayout.layoutsList[keyboardLayout.layout] : null
    readonly property string keyboardLayoutShortName: keyboardLayoutNames ? keyboardLayoutNames.shortName || "" : ""
    readonly property string keyboardLayoutDisplayName: keyboardLayoutNames ? keyboardLayoutNames.displayName || keyboardLayoutShortName : keyboardLayoutShortName
    readonly property string keyboardLayoutLongName: keyboardLayoutNames ? keyboardLayoutNames.longName || keyboardLayoutDisplayName : keyboardLayoutDisplayName
    readonly property int notificationUnreadCount: notifications.unreadNotificationsCount
    readonly property bool hasActivity: keyboardAnnouncementActive || jobActivityEnabled && hasJobs || mediaActivityEnabled && hasPlayer || notificationActivityEnabled && hasNotifications
    readonly property int islandHeight: 36
    readonly property int islandWidth: Math.round(islandHeight * 4.7)
    readonly property real compactArtworkSize: Math.max(18, islandHeight - 8)
    readonly property int popupWidth: popupMode === "control" ? (controlEditMode ? 620 : 430) : 294
    readonly property int popupHeight: popupMode === "control" ? (controlEditMode ? 570 : 540) : 104
    readonly property int popupRadius: popupMode === "control" ? 34 : 26
    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal || Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool plasmaEditMode: Plasmoid.containment?.corona?.editMode ?? false
    readonly property var screens: Placement.screensFrom(Application.screens)
    readonly property string hostScreenName: Placement.nearestScreen(screens, screenGeometry.x + 1, screenGeometry.y + 1)?.name ?? ""
    readonly property bool hiddenForFullScreen: fullScreenWatch.active
    readonly property var popupPlace: islandMover.current ? Placement.popup({
        "x": islandMover.rest.x,
        "y": islandMover.rest.y,
        "width": islandWidth,
        "height": islandHeight
    }, popupWidth, popupHeight, islandMover.current.screen) : { "x": 0, "y": 0, "pillX": 0, "pillY": 0, "down": true }
    // The popup window has content. islandOpen is the shape inside it: grown or pill-sized.
    property bool dialogVisible: false
    property bool islandOpen: false
    property bool panelHidden: false
    // The pill and the popup swap windows while both show the same pill: "opening" waits for the
    // popup's first frame, "closing" for the pill's, so there is never a gap between them.
    property string handover: ""
    property bool popupAcceptsFocus: false
    property bool popupMenuOpen: false
    property bool dialogActive: false
    property bool controlEditMode: false
    property int controlLayoutRevision: 0
    property var controlLayoutDraft: []
    property string systemUsername: ""
    property string systemHostname: ""
    property string profileImageUrl: ""
    property bool bluetoothPowered: false
    property bool bluetoothAvailable: false
    property string bluetoothAdapterName: ""
    property string bluetoothDevicesText: ""
    property var wifiNetworks: []
    property var networkDevices: []
    property var networkAddresses: []
    readonly property var networkState: NetworkState.summarize(networkDevices, networkAddresses, wifiNetworks, enabledConnections.networkingEnabled, enabledConnections.wirelessEnabled && enabledConnections.wirelessHwEnabled)
    property string kdeConnectDevicesText: ""
    property string popupMode: "control"
    property string activityPopupMode: "auto"
    property int mediaPlayerRevision: 0
    property int notificationRevision: 0
    property bool keyboardAnnouncementActive: false
    property int lastUnreadNotificationsCount: 0
    property int lastActiveJobsCount: 0
    property string screenBrightnessDisplayName: ""
    property int screenBrightnessValue: 0
    property int screenBrightnessMax: 100
    property int screenBrightnessVisualPercent: 0
    property bool screenBrightnessVisualPinned: false
    property bool controlDragActive: false
    property var controlDragSource: null
    property string controlDragIcon: ""
    property real controlDragX: 0
    property real controlDragY: 0
    property int controlDragSize: 54
    property int controlDragOffsetCol: 0
    property int controlDragOffsetRow: 0
    property var activeControlPage: null
    property int controlDropCol: -1
    property int controlDropRow: -1
    property bool controlDropOnPalette: false
    property bool controlDropInvalid: false
    property bool controlResizeActive: false
    property var controlResizeSource: null
    property int controlResizeIndex: -1
    property int controlResizeWidthUnits: 1
    property int controlResizeHeightUnits: 1
    readonly property bool controlLayoutDirty: controlEditMode && controlLayoutRevision >= 0 && !sameControlLayout(controlLayoutDraft, committedControlLayout())
    readonly property string accountIconCommand: "sh -c 'user=$(id -un); path=$(qdbus6 org.freedesktop.Accounts /org/freedesktop/Accounts org.freedesktop.Accounts.FindUserByName \"$user\" 2>/dev/null); test -n \"$path\" && qdbus6 org.freedesktop.Accounts \"$path\" org.freedesktop.Accounts.User.IconFile 2>/dev/null'"
    readonly property string wifiScanCommand: "env LC_ALL=C nmcli --colors no -t -f IN-USE,SSID,SIGNAL,DEVICE device wifi list --rescan no"
    readonly property string networkStatusCommand: "env LC_ALL=C nmcli --colors no -t -f TYPE,DEVICE,STATE,CONNECTION device status"
    readonly property string networkIpCommand: "env LC_ALL=C nmcli --colors no -t -f GENERAL.DEVICE,IP4.ADDRESS,IP6.ADDRESS device show"
    readonly property string kdeConnectCommand: "kdeconnect-cli --list-devices"

    onScreensChanged: windowPositionTimer.startOver()
    onAvailableScreenRectChanged: {
        windowPositionTimer.panelsChanged = true;
        windowPositionTimer.startOver();
    }
    onHiddenForFullScreenChanged: {
        if (hiddenForFullScreen)
            closeIsland();

    }
    onControlEditModeChanged: {
        if (!controlEditMode)
            resetControlInteractionState();

    }

    readonly property var controlModules: ModuleRegistry.allModules()

    // The first position is wherever the widget was dropped. From then on only the saved one
    // counts, until it is reset.
    function placeAtHost() {
        const centre = root.mapToGlobal(root.width / 2, root.height / 2);
        islandMover.putAt(centre.x, centre.y);
    }

    function resetPosition() {
        closeIsland();
        placeAtHost();
    }

    function openSettings() {
        const action = Plasmoid.internalAction("configure");
        if (action)
            action.trigger();

    }

    // Only something the user has clicked open takes the keyboard, for Esc and for closing
    // when another window is clicked.
    function openIsland(mode, autoClose, takeFocus) {
        if (hiddenForFullScreen || !islandMover.placed || islandMover.lifted)
            return ;

        const wasMapped = dialogVisible;
        activityPopupTimer.stop();
        popupMode = mode;
        if (!wasMapped) {
            popupMenuOpen = false;
            dialogActive = false;
            popupAcceptsFocus = false;
        }
        if (takeFocus)
            popupAcceptsFocus = true;

        dialogVisible = true;
        if (wasMapped && handover !== "opening") {
            handover = "";
            handoverTimer.stop();
            panelHidden = true;
            islandOpen = true;
        } else {
            handover = "opening";
            handoverTimer.restart();
            popupWindow.requestDrawn();
        }
        if (autoClose)
            activityPopupTimer.restart();

    }

    function closeIsland() {
        if (!dialogVisible)
            return ;

        if (popupMode === "control" && controlEditMode)
            cancelControlEdit();

        // The keyboard is given back once the window closes. Asking for it again while it is
        // still open, because of a quick second click, would confuse KWin.
        activityPopupTimer.stop();
        popupMenuOpen = false;
        resetControlInteractionState();
        if (handover === "closing")
            return ;

        islandOpen = false;
        if (handover === "opening" || !panelHidden) {
            handoverTimer.stop();
            handover = "";
            islandClosed();
        }
    }

    // The popup now shows a pill exactly on top of the real one: start growing.
    function popupDrawn() {
        if (handover !== "opening")
            return ;

        handoverTimer.stop();
        handover = "";
        panelHidden = true;
        islandOpen = true;
    }

    // The shape has shrunk back to the pill: bring the real one back underneath.
    function islandCollapsed() {
        if (islandOpen || !dialogVisible || handover !== "")
            return ;

        handover = "closing";
        panelHidden = false;
        handoverTimer.restart();
        pillWindow.requestDrawn();
    }

    function pillDrawn() {
        islandMover.landed();
        if (handover !== "closing")
            return ;

        handoverTimer.stop();
        handover = "";
        islandClosed();
    }

    function islandClosed() {
        dialogVisible = false;
        panelHidden = false;
        popupAcceptsFocus = false;
        popupMenuOpen = false;
        dialogActive = false;
        Qt.callLater(windowPositionTimer.reopenPill);
        if (keyboardAnnouncementActive) {
            keyboardAnnouncementLifetimeTimer.stop();
            keyboardAnnouncementActive = false;
        }
    }

    function pillClicked() {
        if (dialogVisible) {
            closeIsland();
        } else if (hasActivity) {
            showActivityPopup(false, "auto", true);
        } else {
            showControlCenter();
        }
    }

    function focusIslandDialog() {
        popupAcceptsFocus = true;
        if (popupWindow.requestActivate)
            popupWindow.requestActivate();
    }

    function bump(kind) {
        const requestedProvider = kind && kind !== "auto" ? activityController.providerByKey(kind) : null;
        if (requestedProvider && !requestedProvider.active)
            return ;
        if (!hasActivity)
            return ;

        const nextMode = resolvedActivityMode(kind || "auto");
        if (islandOpen && popupMode === "activity" && activityPopupTimer.running && activityPriority(nextMode) < activityPriority(resolvedActivityMode(activityPopupMode))) {
            activityPopupTimer.restart();
            return ;
        }
        showActivityPopup(true, nextMode);
    }

    function showActivityPopup(autoClose, kind, takeFocus) {
        activityPopupMode = resolvedActivityMode(kind || "auto");
        openIsland("activity", autoClose, takeFocus);
    }

    function showControlCenter() {
        keyboardAnnouncementLifetimeTimer.stop();
        keyboardAnnouncementActive = false;
        root.refreshSystemState();
        root.ensureControlLayout();
        openIsland("control", false, true);
    }

    function toggleControlCenter() {
        if (islandOpen && popupMode === "control") {
            closeIsland();
            return ;
        }
        showControlCenter();
    }

    function rowValue(row, role, fallbackValue) {
        notificationRevision;
        if (row < 0 || notifications.count <= row)
            return fallbackValue;

        const value = notifications.data(notifications.index(row, 0), role);
        return value === undefined || value === null ? fallbackValue : value;
    }

    function firstRowOfType(type) {
        for (let i = 0; i < notifications.count; ++i) {
            if (rowValue(i, NotificationManager.Notifications.TypeRole, NotificationManager.Notifications.NoType) === type)
                return i;

        }
        return -1;
    }

    function notificationRows(limit) {
        // Read here as well as in rowValue(), which isn't reached while the list is empty.
        // Otherwise a first notification went unnoticed until it expired.
        notificationRevision;
        const out = [];
        const maxRows = Math.max(0, Math.round(finiteNumber(limit, 0)));
        for (let i = 0; i < notifications.count; ++i) {
            if (rowValue(i, NotificationManager.Notifications.TypeRole, NotificationManager.Notifications.NoType) !== NotificationManager.Notifications.NotificationType)
                continue;

            out.push(i);
            if (maxRows > 0 && out.length >= maxRows)
                break;

        }
        return out;
    }

    function notificationCount() {
        return notificationRows(0).length;
    }

    function notificationAppName(row) {
        const appName = cleanText(rowValue(row, NotificationManager.Notifications.ApplicationNameRole, ""));
        if (appName.length > 0)
            return appName;

        const desktopEntry = cleanText(rowValue(row, NotificationManager.Notifications.DesktopEntryRole, ""));
        return desktopEntry.length > 0 ? desktopEntry : i18n("Notification");
    }

    function notificationTitle(row) {
        const summary = cleanText(rowValue(row, NotificationManager.Notifications.SummaryRole, ""));
        return summary.length > 0 ? summary : notificationAppName(row);
    }

    function notificationBody(row) {
        return TextUtils.truncate(notificationPlainText(rowValue(row, NotificationManager.Notifications.BodyRole, "")), notificationBodyCharacters);
    }

    function notificationAppIcon(row) {
        const applicationIcon = rowValue(row, NotificationManager.Notifications.ApplicationIconNameRole, "");
        if (hasVisualValue(applicationIcon))
            return applicationIcon;

        const desktopEntry = cleanText(rowValue(row, NotificationManager.Notifications.DesktopEntryRole, ""));
        return desktopEntry.length > 0 ? desktopEntry : "notifications";
    }

    function notificationMainIcon(row) {
        const icon = rowValue(row, NotificationManager.Notifications.IconNameRole, "");
        return hasVisualValue(icon) ? icon : notificationAppIcon(row);
    }

    function notificationMainImage(row) {
        const image = rowValue(row, NotificationManager.Notifications.ImageRole, null);
        if (hasVisualValue(image))
            return image;

        const urls = rowValue(row, NotificationManager.Notifications.UrlsRole, []);
        if (!urls || urls.length === undefined)
            return null;
        for (let i = 0; i < urls.length; ++i) {
            const candidate = String(urls[i] || "");
            const path = candidate.split(/[?#]/)[0].toLowerCase();
            if (/\.(avif|bmp|gif|heic|heif|jpe?g|png|svgz?|webp)$/.test(path))
                return urls[i];
        }
        return null;
    }

    function notificationHasMainImage(row) {
        return hasVisualValue(notificationMainImage(row));
    }

    function notificationIcon(row) {
        return notificationMainIcon(row);
    }

    function notificationAccent(row) {
        const urgency = notificationUrgency(row);
        if (urgency >= 2)
            return "#ff453a";
        if (urgency <= 0)
            return "#8f9099";
        return "#ff9f0a";
    }

    function notificationUrgency(row) {
        return finiteNumber(rowValue(row, NotificationManager.Notifications.UrgencyRole, 1), 1);
    }

    function notificationLatestRow() {
        const rows = notificationRows(1);
        return rows.length > 0 ? rows[0] : -1;
    }

    function notificationStatusText() {
        const count = notificationCount();
        if (count <= 0)
            return i18n("Quiet");
        if (count === 1)
            return i18n("1 notification");
        return i18np("%1 notification", "%1 notifications", count);
    }

    function notificationOverflowCount(limit) {
        return Math.max(0, notificationCount() - Math.max(0, Math.round(finiteNumber(limit, 0))));
    }

    function openNotification(row) {
        if (row < 0 || notifications.count <= row)
            return ;

        if (rowValue(row, NotificationManager.Notifications.ExpiredRole, false)
                || !rowValue(row, NotificationManager.Notifications.HasDefaultActionRole, false))
            return ;

        const idx = notifications.index(row, 0);
        if (notifications.invokeDefaultAction)
            notifications.invokeDefaultAction(idx);
    }

    function activeRowFor(kind) {
        const mode = resolvedActivityMode(kind || "auto");
        if (mode === "notice") {
            const noticeRow = firstRowOfType(NotificationManager.Notifications.NotificationType);
            if (noticeRow >= 0)
                return noticeRow;
        }

        if (mode === "job") {
            const jobRow = firstRowOfType(NotificationManager.Notifications.JobType);
            if (jobRow >= 0)
                return jobRow;
        }

        const job = firstRowOfType(NotificationManager.Notifications.JobType);
        if (job >= 0)
            return job;

        const notice = firstRowOfType(NotificationManager.Notifications.NotificationType);
        return notice >= 0 ? notice : 0;
    }

    function activeRow() {
        return activeRowFor("auto");
    }

    function cleanText(text) {
        return TextUtils.cleanText(text);
    }

    function notificationPlainText(text) {
        return TextUtils.plainText(text);
    }

    function hasVisualValue(value) {
        if (value === undefined || value === null)
            return false;
        return typeof value !== "string" || value.trim().length > 0;
    }

    function finiteNumber(value, fallbackValue) {
        const number = Number(value);
        return isFinite(number) ? number : fallbackValue;
    }

    function clampNumber(value, minimumValue, maximumValue) {
        const minimum = finiteNumber(minimumValue, 0);
        const maximum = Math.max(minimum, finiteNumber(maximumValue, minimum));
        return Math.max(minimum, Math.min(maximum, finiteNumber(value, minimum)));
    }

    function percentFromRatio(value, maximumValue) {
        const maximum = Math.max(1, finiteNumber(maximumValue, 1));
        return Math.round(clampNumber(value, 0, maximum) / maximum * 100);
    }

    function firstValidNumber(values, fallbackValue) {
        for (let i = 0; i < values.length; ++i) {
            const number = Number(values[i]);
            if (isFinite(number))
                return number;

        }
        return fallbackValue;
    }

    function commandStdout(data) {
        if (!data)
            return "";

        if (data.stdout !== undefined && data.stdout !== null)
            return data.stdout;

        return data["stdout"] || "";
    }

    function resetControlInteractionState() {
        controlDragActive = false;
        controlResizeActive = false;
        controlDropCol = -1;
        controlDropRow = -1;
        controlDropOnPalette = false;
        controlDropInvalid = false;
        controlDragSource = null;
        controlDragOffsetCol = 0;
        controlDragOffsetRow = 0;
        controlResizeSource = null;
        controlResizeIndex = -1;
        controlResizeWidthUnits = 1;
        controlResizeHeightUnits = 1;
    }

    function mediaText(value) {
        return String(value || "").replace(/\s+/g, " ").trim();
    }

    function mediaHasMetadata(playerLike) {
        if (!playerLike)
            return false;

        return mediaText(playerLike.track).length > 0 || mediaText(playerLike.artist).length > 0 || mediaText(playerLike.album).length > 0 || mediaText(playerLike.artUrl).length > 0 || finiteNumber(playerLike.length, 0) > 0;
    }

    function mediaIsBrowserish(playerLike) {
        if (!playerLike)
            return false;

        const name = (mediaText(playerLike.identity) + " " + mediaText(playerLike.desktopEntry)).toLowerCase();
        return name.indexOf("vivaldi") !== -1 || name.indexOf("chromium") !== -1 || name.indexOf("chrome") !== -1 || name.indexOf("firefox") !== -1 || name.indexOf("browser") !== -1;
    }

    function mediaPlayerScore(playerLike) {
        if (!playerLike)
            return -1;

        const status = playerLike.playbackStatus;
        const hasMetadata = mediaHasMetadata(playerLike);
        if (status === Mpris.PlaybackStatus.Stopped)
            return -1;

        if (status !== Mpris.PlaybackStatus.Playing && !hasMetadata)
            return -1;

        let score = 0;
        if (status === Mpris.PlaybackStatus.Playing)
            score += 1000;
        else if (status === Mpris.PlaybackStatus.Paused)
            score += 500;
        else
            score += 100;

        if (mediaText(playerLike.track).length > 0)
            score += 80;
        if (mediaText(playerLike.artist).length > 0)
            score += 45;
        if (mediaText(playerLike.album).length > 0)
            score += 20;
        if (mediaText(playerLike.artUrl).length > 0)
            score += 20;
        if (finiteNumber(playerLike.length, 0) > 0)
            score += 25;
        if (playerLike.canControl)
            score += 10;
        if (playerLike.canPlay || playerLike.canPause)
            score += 10;
        if (mediaIsBrowserish(playerLike) && !hasMetadata)
            score -= 400;

        return score;
    }

    function bestMediaPlayer() {
        mediaPlayerRevision;
        let best = null;
        let bestScore = -1;
        if (mediaPlayerInstantiator) {
            for (let i = 0; i < mediaPlayerInstantiator.count; ++i) {
                const candidate = mediaPlayerInstantiator.objectAt(i);
                const score = mediaPlayerScore(candidate);
                if (score > bestScore) {
                    best = candidate ? candidate.playerContainer : null;
                    bestScore = score;
                }
            }
        }

        const fallbackScore = mediaPlayerScore(rawPlayer);
        if (fallbackScore > bestScore) {
            best = rawPlayer;
            bestScore = fallbackScore;
        }

        return bestScore >= 0 ? best : null;
    }

    function mediaPrevious() {
        const current = player;
        if (current && current.canGoPrevious)
            current.Previous();
    }

    function mediaPlayPause() {
        const current = player;
        if (current && (current.canPlay || current.canPause))
            current.PlayPause();
    }

    function mediaNext() {
        const current = player;
        if (current && current.canGoNext)
            current.Next();
    }

    function formatMediaTime(value) {
        const seconds = Math.max(0, Math.floor(finiteNumber(value, 0) / 1000000));
        const minutes = Math.floor(seconds / 60);
        const remainder = seconds % 60;
        return minutes + ":" + (remainder < 10 ? "0" : "") + remainder;
    }

    function formatMediaProgress(position, length) {
        return formatMediaTime(position) + " / " + formatMediaTime(length);
    }

    function activeJobRow() {
        return firstRowOfType(NotificationManager.Notifications.JobType);
    }

    function jobDetails(row) {
        return rowValue(row, NotificationManager.Notifications.JobDetailsRole, null);
    }

    function jobTitle(row) {
        const details = jobDetails(row);
        const title = cleanText(details && details.summary ? details.summary : rowValue(row, NotificationManager.Notifications.SummaryRole, ""));
        return title.length > 0 ? title : i18n("Working");
    }

    function jobText(row) {
        const details = jobDetails(row);
        const text = cleanText(details && details.text ? details.text : rowValue(row, NotificationManager.Notifications.BodyRole, ""));
        if (text.length > 0)
            return text;
        const appName = cleanText(details && details.applicationName ? details.applicationName : rowValue(row, NotificationManager.Notifications.ApplicationNameRole, ""));
        return appName;
    }

    function jobIcon(row) {
        const details = jobDetails(row);
        const icon = details && details.applicationIconName ? details.applicationIconName : rowValue(row, NotificationManager.Notifications.ApplicationIconNameRole, "");
        if (hasVisualValue(icon))
            return icon;
        const desktopEntry = cleanText(details && details.desktopEntry ? details.desktopEntry : rowValue(row, NotificationManager.Notifications.DesktopEntryRole, ""));
        return desktopEntry.length > 0 ? desktopEntry : "folder-download";
    }

    function jobState(row) {
        const details = jobDetails(row);
        if (details && details.state !== undefined)
            return details.state;
        return rowValue(row, NotificationManager.Notifications.JobStateRole, NotificationManager.Notifications.JobStateRunning);
    }

    function jobPercentage(row) {
        const details = jobDetails(row);
        const percentage = details && details.percentage !== undefined ? details.percentage : rowValue(row, NotificationManager.Notifications.PercentageRole, -1);
        return Math.max(-1, Math.min(100, Math.round(finiteNumber(percentage, -1))));
    }

    function jobSuspendable(row) {
        const details = jobDetails(row);
        return details && details.suspendable !== undefined ? details.suspendable : Boolean(rowValue(row, NotificationManager.Notifications.SuspendableRole, false));
    }

    function jobKillable(row) {
        const details = jobDetails(row);
        return details && details.killable !== undefined ? details.killable : Boolean(rowValue(row, NotificationManager.Notifications.KillableRole, false));
    }

    function jobIsSuspended(row) {
        return jobState(row) === NotificationManager.Notifications.JobStateSuspended;
    }

    function toggleJobSuspended(row) {
        if (row < 0 || row >= notifications.count || !jobSuspendable(row))
            return ;
        const idx = notifications.index(row, 0);
        if (jobIsSuspended(row))
            notifications.resumeJob(idx);
        else
            notifications.suspendJob(idx);
    }

    function cancelJob(row) {
        if (row < 0 || row >= notifications.count || !jobKillable(row))
            return ;
        notifications.killJob(notifications.index(row, 0));
    }

    function formatByteSize(bytes) {
        let value = Math.max(0, finiteNumber(bytes, 0));
        const units = ["B", "KiB", "MiB", "GiB", "TiB"];
        let unit = 0;
        while (value >= 1024 && unit < units.length - 1) {
            value /= 1024;
            unit++;
        }
        const decimals = unit === 0 || value >= 100 ? 0 : value >= 10 ? 1 : 2;
        return value.toFixed(decimals) + " " + units[unit];
    }

    function jobDetailsText(row) {
        const details = jobDetails(row);
        if (!details)
            return jobIsSuspended(row) ? i18n("Paused") : "";
        if (jobIsSuspended(row))
            return i18n("Paused");
        if (finiteNumber(details.speed, 0) > 0)
            return formatByteSize(details.speed) + "/s";
        const processed = finiteNumber(details.processedBytes, 0);
        const total = finiteNumber(details.totalBytes, 0);
        if (total > 0)
            return i18n("%1 of %2", formatByteSize(processed), formatByteSize(total));
        return cleanText(details.applicationName || "");
    }

    function announceKeyboardLayout() {
        if (!keyboardLayoutActivityEnabled)
            return ;
        keyboardAnnouncementActive = true;
        keyboardAnnouncementLifetimeTimer.restart();
        bump("keyboard");
    }

    function primaryTextFor(kind) {
        const provider = activityController.providerFor(kind || "auto");
        return provider && provider.title.length > 0 ? provider.title : i18n("Control Center");
    }

    function primaryText() {
        return primaryTextFor("auto");
    }

    function secondaryTextFor(kind) {
        const provider = activityController.providerFor(kind || "auto");
        return provider ? provider.subtitle : i18n("Brightness, audio, network, power");
    }

    function secondaryText() {
        return secondaryTextFor("auto");
    }

    function resolvedActivityMode(kind) {
        return activityController.keyFor(kind || "auto");
    }

    function activityPriority(kind) {
        return activityController.priorityFor(kind || "auto");
    }

    function activityMode() {
        return activityController.currentKey;
    }

    function popupActivityMode() {
        return popupMode === "activity" ? resolvedActivityMode(activityPopupMode) : activityMode();
    }

    function activityArtworkFor(kind) {
        const provider = activityController.providerFor(kind || "auto");
        return provider ? provider.artwork : null;
    }

    function activityProgressVisible(kind) {
        const provider = activityController.providerFor(kind || "auto");
        return provider ? provider.progressVisible : false;
    }

    function activityProgressTo(kind) {
        const provider = activityController.providerFor(kind || "auto");
        return provider ? provider.progressTo : 1;
    }

    function activityProgressValue(kind) {
        const provider = activityController.providerFor(kind || "auto");
        return provider ? provider.progressValue : 0;
    }

    function activityProgressAccent(kind) {
        const provider = activityController.providerFor(kind || "auto");
        return provider ? provider.progressAccent : "#5ac8fa";
    }

    function activityShowsMediaControls(kind) {
        const provider = activityController.providerFor(kind || "auto");
        return provider ? provider.mediaControlsVisible : false;
    }

    function screenBrightnessPercent() {
        if (screenBrightnessDisplayName.length > 0 && screenBrightnessMax > 0)
            return percentFromRatio(screenBrightnessValue, screenBrightnessMax);

        const displays = screenBrightness.displays;
        if (!screenBrightness.isBrightnessAvailable || !displays || displays.count <= 0)
            return 0;

        const idx = displays.index(0, 0);
        const value = firstValidNumber([displays.data(idx, 258), displays.data(idx, 257)], 0);
        const max = firstValidNumber([displays.data(idx, 259), displays.data(idx, 260)], 100);
        return percentFromRatio(value, max);
    }

    function displayedScreenBrightnessPercent() {
        if (!screenBrightness.isBrightnessAvailable)
            return 0;

        return screenBrightnessVisualPinned ? screenBrightnessVisualPercent : screenBrightnessPercent();
    }

    function syncScreenBrightnessDisplay(displayName, value, max) {
        const safeMax = Math.max(1, Math.round(finiteNumber(max, 100)));
        const safeValue = Math.round(clampNumber(value, 0, safeMax));
        const percent = percentFromRatio(safeValue, safeMax);

        screenBrightnessDisplayName = displayName || "";
        screenBrightnessValue = safeValue;
        screenBrightnessMax = safeMax;

        if (!screenBrightnessVisualPinned || Math.abs(percent - screenBrightnessVisualPercent) <= 1) {
            screenBrightnessVisualPercent = percent;
            screenBrightnessVisualPinned = false;
        }
    }

    function setScreenBrightnessPercent(value) {
        if (!screenBrightness.isBrightnessAvailable)
            return ;

        const percent = Math.round(clampNumber(value, 0, 100));
        screenBrightnessVisualPercent = percent;
        screenBrightnessVisualPinned = true;
        screenBrightnessSettleTimer.restart();

        if (screenBrightnessDisplayName.length > 0 && screenBrightnessMax > 0) {
            screenBrightness.setBrightness(screenBrightnessDisplayName, Math.round(screenBrightnessMax * percent / 100));
        } else {
            screenBrightness.adjustBrightnessRatio((percent - screenBrightnessPercent()) / 100);
        }
    }

    function keyboardBrightnessPercent() {
        if (!keyboardBrightness.isBrightnessAvailable || keyboardBrightness.brightnessMax <= 0)
            return 0;

        const value = finiteNumber(keyboardBrightness.brightness, 0);
        const max = finiteNumber(keyboardBrightness.brightnessMax, 0);
        return max > 0 ? percentFromRatio(value, max) : 0;
    }

    function setKeyboardBrightnessPercent(value) {
        if (!keyboardBrightness.isBrightnessAvailable || keyboardBrightness.brightnessMax <= 0)
            return ;

        const percent = clampNumber(value, 0, 100);
        keyboardBrightness.brightness = Math.round(keyboardBrightness.brightnessMax * percent / 100);
    }

    function adjustSystemVolume(up) {
        if (up)
            GlobalService.volumeUp();
        else
            GlobalService.volumeDown();
    }

    function defaultSink() {
        return PreferredDevice.sink || null;
    }

    function systemVolumePercent() {
        const sink = defaultSink();
        if (!sink)
            return 0;

        const volume = finiteNumber(sink.volume, 0);
        return Math.max(0, Math.min(150, percentFromRatio(volume, PulseAudio.NormalVolume)));
    }

    function setSystemVolumePercent(value) {
        const sink = defaultSink();
        if (!sink)
            return ;

        const percent = clampNumber(value, 0, 150);
        sink.muted = false;
        sink.volume = Math.round(PulseAudio.NormalVolume * percent / 100);
    }

    function toggleSystemMute() {
        const sink = defaultSink();
        if (sink)
            sink.muted = !sink.muted;
        else
            GlobalService.globalMute();
    }

    function launchPavucontrol() {
        executable.exec("pavucontrol");
    }

    function launchNetworkSettings() {
        executable.exec("kcmshell6 kcm_networkmanagement");
    }

    function launchBluetoothSettings() {
        executable.exec("kcmshell6 kcm_bluetooth");
    }

    function launchDisplaySettings() {
        executable.exec("kcmshell6 kcm_kscreen");
    }

    function launchNotificationSettings() {
        executable.exec("kcmshell6 kcm_notifications");
    }

    function lockScreen() {
        executable.exec("loginctl lock-session");
        closeIsland();
    }

    function runPowerAction(action) {
        if (action === "lock")
            executable.exec("loginctl lock-session");
        else if (action === "logout")
            executable.exec("qdbus6 org.kde.Shutdown /Shutdown logout");
        else if (action === "sleep")
            executable.exec("systemctl suspend");
        else if (action === "hibernate")
            executable.exec("systemctl hibernate");
        else if (action === "reboot")
            executable.exec("systemctl reboot");
        else if (action === "shutdown")
            executable.exec("systemctl poweroff");
        closeIsland();
    }

    function launchKdeConnectSettings() {
        executable.exec("kdeconnect-app");
    }

    function launchAppearanceSettings() {
        executable.exec("kcmshell6 kcm_lookandfeel");
    }

    function launchSystemSettings() {
        executable.exec("systemsettings");
    }

    function launchPowerSettings() {
        executable.exec("kcmshell6 kcm_powerdevilprofilesconfig");
    }

    function toggleBluetoothPower() {
        executable.exec(bluetoothPowered ? "bluetoothctl power off" : "bluetoothctl power on");
        bluetoothRefreshTimer.restart();
    }

    function launchBluetoothDiscovery() {
        executable.exec("kcmshell6 kcm_bluetooth");
    }

    function toggleAppearanceMode() {
        Brightness.DarkModeControl.darkMode = !Brightness.DarkModeControl.darkMode;
    }

    function profileFaceUrl() {
        if (profileImageUrl.length > 0)
            return profileImageUrl;

        const user = systemUsername || "";
        return user.length > 0 ? "file:///var/lib/AccountsService/icons/" + user : "";
    }

    function refreshSystemState() {
        executable.exec("whoami");
        executable.exec("hostname");
        executable.exec(accountIconCommand);
        refreshConnectivityState();
    }

    function refreshConnectivityState() {
        executable.exec("bluetoothctl show");
        executable.exec("bluetoothctl devices Connected");
        refreshWifiNetworks();
        executable.exec(kdeConnectCommand);
    }

    function defaultControlLayout() {
        return ModuleRegistry.defaultLayout();
    }

    function controlModuleMinSize(id) {
        return ModuleRegistry.minSize(id);
    }

    function controlModuleMaxSize(id) {
        return ModuleRegistry.maxSize(id);
    }

    function controlModuleDefaultSize(id) {
        return ModuleRegistry.defaultSize(id);
    }

    function clampedControlModule(id, widthUnits, heightUnits) {
        const minSize = controlModuleMinSize(id);
        const maxSize = controlModuleMaxSize(id);
        return {
            "w": Math.round(clampNumber(widthUnits, minSize.w, maxSize.w)),
            "h": Math.round(clampNumber(heightUnits, minSize.h, maxSize.h))
        };
    }

    function committedControlLayout() {
        const raw = Plasmoid.configuration.controlCenterLayoutJson || "";
        if (raw.length > 0) {
            try {
                const parsed = JSON.parse(raw);
                if (Array.isArray(parsed) && parsed.length > 0)
                    return sanitizeControlLayout(parsed);

            } catch (e) {
                console.warn("Dynamic Island: invalid control center layout JSON", e);
            }
        }
        return defaultControlLayout();
    }

    function controlLayout() {
        controlLayoutRevision;
        if (controlEditMode && Array.isArray(controlLayoutDraft))
            return sanitizeControlLayout(controlLayoutDraft);

        return committedControlLayout();
    }

    function sanitizeControlLayout(layout) {
        const maxRows = 64;
        const known = {};
        for (let i = 0; i < controlModules.length; ++i)
            known[controlModules[i].id] = true;

        const out = [];
        const seen = {};
        for (let j = 0; j < layout.length; ++j) {
            const item = layout[j] || {};
            if (!known[item.id] || seen[item.id])
                continue;

            const migrated = item.v === 2;
            const size = clampedControlModule(item.id, finiteNumber(item.w, 1) * (migrated ? 1 : 2), finiteNumber(item.h, 1) * (migrated ? 1 : 2));
            const col = isFinite(Number(item.col)) ? Math.round(clampNumber(item.col, 0, 7)) : -1;
            const row = isFinite(Number(item.row)) ? Math.max(0, Math.round(finiteNumber(item.row, 0))) : -1;
            const saved = {
                "id": item.id,
                "w": size.w,
                "h": size.h,
                "v": 2
            };
            if (col >= 0 && row >= 0) {
                saved.col = Math.min(8 - size.w, col);
                saved.row = Math.min(maxRows - size.h, row);
            }
            seen[item.id] = true;
            out.push(saved);
        }
        return out.length > 0 ? out : defaultControlLayout();
    }

    function sameControlLayout(left, right) {
        return JSON.stringify(sanitizeControlLayout(left || [])) === JSON.stringify(sanitizeControlLayout(right || []));
    }

    function saveControlLayout(layout) {
        Plasmoid.configuration.controlCenterLayoutJson = JSON.stringify(sanitizeControlLayout(layout));
        controlLayoutRevision++;
    }

    function updateControlLayout(layout) {
        if (controlEditMode) {
            controlLayoutDraft = sanitizeControlLayout(layout);
            controlLayoutRevision++;
        } else {
            saveControlLayout(layout);
        }
    }

    function ensureControlLayout() {
        if (!Plasmoid.configuration.controlCenterLayoutJson || Plasmoid.configuration.controlCenterLayoutJson.length === 0)
            saveControlLayout(defaultControlLayout());

    }

    function beginControlEdit() {
        controlLayoutDraft = committedControlLayout();
        controlEditMode = true;
        controlLayoutRevision++;
    }

    function saveControlEdit() {
        if (!controlEditMode)
            return ;

        if (controlLayoutDirty)
            saveControlLayout(controlLayoutDraft);

        controlLayoutDraft = [];
        controlEditMode = false;
    }

    function cancelControlEdit() {
        if (!controlEditMode)
            return ;

        controlLayoutDraft = [];
        controlEditMode = false;
        controlLayoutRevision++;
    }

    function resetControlLayout() {
        updateControlLayout(defaultControlLayout());
    }

    function removeControlModule(index) {
        const layout = controlLayout();
        if (index < 0 || index >= layout.length)
            return ;

        layout.splice(index, 1);
        updateControlLayout(layout);
    }

    function addControlModule(id) {
        insertControlModule(id, -1);
    }

    function insertControlModule(id, target) {
        const layout = controlLayout();
        for (let i = 0; i < layout.length; ++i) {
            if (layout[i].id === id)
                return ;

        }
        const item = controlModuleDefaultSize(id);
        if (target >= 0 && target <= layout.length)
            layout.splice(target, 0, item);
        else
            layout.push(item);

        updateControlLayout(layout);
    }

    function moduleInfo(id) {
        return ModuleRegistry.info(id);
    }

    function moduleIcon(id) {
        return ModuleRegistry.icon(id, {
            "wifiEnabled": enabledConnections.wirelessEnabled,
            "batteryCharging": batteryControl.pluggedIn,
            "powerProfileIcon": powerProfileIcon()
        });
    }

    function toggleWifi() {
        networkHandler.enableWireless(!enabledConnections.wirelessEnabled);
        wifiRefreshTimer.restart();
    }

    function refreshWifiNetworks() {
        executable.exec(wifiScanCommand);
        executable.exec(networkStatusCommand);
        executable.exec(networkIpCommand);
    }

    function wifiTitle() {
        if (!enabledConnections.wirelessHwEnabled)
            return i18n("Unavailable");
        return enabledConnections.wirelessEnabled ? i18n("On") : i18n("Off");
    }

    function wifiPrimaryNetwork() {
        return networkState.wifiSummary;
    }

    function wifiSignalPercent() {
        return Math.max(0, networkState.wifiSignal);
    }

    function parseBluetoothDevices(text) {
        const lines = String(text || "").split("\n");
        const out = [];
        for (let i = 0; i < lines.length; ++i) {
            const line = String(lines[i] || "").trim();
            if (line.length <= 0)
                continue;

            const parts = line.split(/\s+/);
            out.push(parts.length > 2 ? parts.slice(2).join(" ") : line);
        }
        return out.join("\n");
    }

    function parseBluetoothAvailable(text) {
        const out = String(text || "");
        return out.indexOf("Controller ") !== -1 || out.indexOf("Powered:") !== -1 || out.indexOf("Alias:") !== -1;
    }

    function parseBluetoothAdapterName(text) {
        const lines = String(text || "").split("\n");
        for (let i = 0; i < lines.length; ++i) {
            const line = String(lines[i] || "").trim();
            if (line.indexOf("Alias:") === 0)
                return cleanText(line.slice(6));
            if (line.indexOf("Name:") === 0)
                return cleanText(line.slice(5));
        }
        return "";
    }

    function bluetoothDeviceCount() {
        if (bluetoothDevicesText.length <= 0)
            return 0;
        return bluetoothDevicesText.split("\n").filter(function(line) {
            return String(line || "").trim().length > 0;
        }).length;
    }

    function bluetoothSummary() {
        if (!bluetoothAvailable)
            return i18n("No adapter");
        if (!bluetoothPowered)
            return i18n("Off");
        const count = bluetoothDeviceCount();
        if (count <= 0)
            return i18n("On");
        return count === 1 ? bluetoothDevicesText.split("\n")[0] : i18np("%1 device", "%1 devices", count);
    }

    function bluetoothDetail() {
        if (!bluetoothAvailable)
            return i18n("Bluetooth adapter unavailable");
        if (!bluetoothPowered)
            return i18n("Radio disabled");
        if (bluetoothDevicesText.length > 0)
            return bluetoothDevicesText;
        return bluetoothAdapterName.length > 0 ? bluetoothAdapterName : i18n("No connected devices");
    }

    function parseKdeConnectDevices(text) {
        const lines = String(text || "").split("\n");
        const out = [];
        const seen = {};
        for (let i = 0; i < lines.length; ++i) {
            const device = parseKdeConnectDeviceLine(lines[i]);
            if (!device || device.name.length <= 0)
                continue;

            const key = device.id.length > 0 ? device.id : device.name;
            if (seen[key])
                continue;

            seen[key] = true;
            out.push(device.name + "|" + device.id + "|" + device.status + "|" + (device.reachable ? "1" : "0") + "|" + (device.paired ? "1" : "0"));
        }
        return out.join("\n");
    }

    function parseKdeConnectDeviceLine(line) {
        let text = cleanText(line);
        if (text.length <= 0 || text.indexOf("0 devices found") !== -1 || text.indexOf("No devices") !== -1)
            return null;

        if (text.indexOf("- ") === 0)
            text = text.slice(2);

        let name = text;
        let id = "";
        let status = "";
        const idMatch = text.match(/^(.*?):\s*([^()\s]+)\s*(?:\((.*)\))?$/);
        if (idMatch) {
            name = cleanText(idMatch[1]);
            id = cleanText(idMatch[2]);
            status = cleanText(idMatch[3] || "");
        } else {
            const legacyStatus = text.match(/^(.*?)\s+-\s+(.*)$/);
            if (legacyStatus) {
                name = cleanText(legacyStatus[1]);
                status = cleanText(legacyStatus[2]);
            }
            const inlineId = name.match(/^(.*?)\s*\(id:\s*([^)]+)\)$/i);
            if (inlineId) {
                name = cleanText(inlineId[1]);
                id = cleanText(inlineId[2]);
            }
        }

        status = status.replace(/\band\b/gi, ",").replace(/\s*,\s*/g, ", ");
        const lower = status.toLowerCase();
        return {
            "name": name,
            "id": id,
            "status": status.length > 0 ? status : "available",
            "reachable": lower.indexOf("reachable") !== -1 || lower.indexOf("available") !== -1,
            "paired": lower.indexOf("paired") !== -1 || lower.indexOf("trusted") !== -1
        };
    }

    function kdeConnectSummary() {
        if (kdeConnectDevicesText.length <= 0)
            return i18n("No devices");
        const devices = kdeConnectDevices(0);
        const reachable = kdeConnectReachableCount();
        if (devices.length <= 0)
            return i18n("No devices");
        if (devices.length === 1)
            return devices[0].name;
        if (reachable > 0)
            return i18np("%1 reachable device", "%1 reachable devices", reachable);
        return i18np("%1 paired device", "%1 paired devices", devices.length);
    }

    function kdeConnectRows(limit) {
        const devices = kdeConnectDevices(limit);
        const rows = [];
        for (let i = 0; i < devices.length; ++i)
            rows.push(devices[i].name);
        return rows;
    }

    function kdeConnectDevices(limit) {
        const devices = [];
        const lines = kdeConnectDevicesText.length > 0 ? kdeConnectDevicesText.split("\n") : [];
        const maxRows = Math.max(0, Math.round(finiteNumber(limit, 0)));
        for (let i = 0; i < lines.length; ++i) {
            const parts = String(lines[i]).split("|");
            const name = cleanText(parts[0]);
            if (name.length <= 0)
                continue;

            devices.push({
                "name": name,
                "id": cleanText(parts[1]),
                "status": cleanText(parts[2] || "available"),
                "reachable": parts[3] === "1",
                "paired": parts[4] === "1"
            });
            if (maxRows > 0 && devices.length >= maxRows)
                break;
        }
        return devices;
    }

    function kdeConnectReachableCount() {
        const devices = kdeConnectDevices(0);
        let count = 0;
        for (let i = 0; i < devices.length; ++i) {
            if (devices[i].reachable)
                count++;
        }
        return count;
    }

    function refreshKdeConnectDevices() {
        executable.exec("kdeconnect-cli --refresh");
        executable.exec(kdeConnectCommand);
    }

    function shellQuote(text) {
        return "'" + String(text || "").replace(/'/g, "'\"'\"'") + "'";
    }

    function runKdeConnectDeviceAction(deviceId, action) {
        const id = cleanText(deviceId);
        if (id.length <= 0)
            return ;

        if (action === "ping")
            executable.exec("kdeconnect-cli --device " + shellQuote(id) + " --ping");
        else if (action === "ring")
            executable.exec("kdeconnect-cli --device " + shellQuote(id) + " --ring");
        else if (action === "mount")
            executable.exec("kdeconnect-cli --device " + shellQuote(id) + " --mount");
        else if (action === "notifications")
            executable.exec("kdeconnect-cli --device " + shellQuote(id) + " --list-notifications");
    }

    function beginControlDrag(source, item, mouse, size) {
        if (!root.controlEditMode || !popupWindow.host || !source || !item || !mouse || !item.mapToItem)
            return ;

        const pos = item.mapToItem(popupWindow.host, mouse.x, mouse.y);
        controlDragSource = source;
        controlDragIcon = moduleIcon(source.moduleId);
        controlDragSize = Math.max(32, Math.min(96, finiteNumber(size, 54)));
        controlDragX = pos.x - controlDragSize / 2;
        controlDragY = pos.y - controlDragSize / 2;
        controlDragActive = true;
    }

    function updateControlDrag(item, mouse) {
        if (!controlDragActive || !popupWindow.host || !item || !mouse || !item.mapToItem)
            return ;

        const pos = item.mapToItem(popupWindow.host, mouse.x, mouse.y);
        controlDragX = pos.x - controlDragSize / 2;
        controlDragY = pos.y - controlDragSize / 2;
        if (activeControlPage)
            activeControlPage.previewControlDrop(pos.x, pos.y);
    }

    function endControlDrag(item, mouse, commit) {
        if (commit && controlDragActive && activeControlPage && popupWindow.host && item && mouse && item.mapToItem) {
            const pos = item.mapToItem(popupWindow.host, mouse.x, mouse.y);
            activeControlPage.finishControlDrop(controlDragSource, pos.x, pos.y);
        }

        controlDragActive = false;
        controlDropCol = -1;
        controlDropRow = -1;
        controlDropOnPalette = false;
        controlDragOffsetCol = 0;
        controlDragOffsetRow = 0;
        Qt.callLater(function() {
            if (!controlDragActive)
                controlDragSource = null;

        });
    }

    function beginControlResize(source) {
        if (!root.controlEditMode || !source || !activeControlPage)
            return ;

        if (source.moduleIndex < 0)
            return ;

        controlResizeSource = source;
        controlResizeIndex = source.moduleIndex;
        controlResizeWidthUnits = source.moduleWidthUnits;
        controlResizeHeightUnits = source.moduleHeightUnits;
        controlResizeActive = true;
    }

    function updateControlResize(source, widthUnits, heightUnits) {
        if (!controlResizeActive || !source || source !== controlResizeSource)
            return ;

        const size = clampedControlModule(source.moduleId, widthUnits, heightUnits);
        controlResizeWidthUnits = size.w;
        controlResizeHeightUnits = size.h;
    }

    function endControlResize(source, commit) {
        if (commit && controlResizeActive && activeControlPage && source && source === controlResizeSource)
            activeControlPage.commitControlResize(source, controlResizeWidthUnits, controlResizeHeightUnits);

        controlResizeActive = false;
        controlResizeSource = null;
        controlResizeIndex = -1;
        controlResizeWidthUnits = 1;
        controlResizeHeightUnits = 1;
    }

    function clearNotifications() {
        for (let i = notifications.count - 1; i >= 0; --i) {
            if (rowValue(i, NotificationManager.Notifications.TypeRole, NotificationManager.Notifications.NoType) !== NotificationManager.Notifications.NotificationType)
                continue;

            if (rowValue(i, NotificationManager.Notifications.ClosableRole, true))
                notifications.close(notifications.index(i, 0));
        }

    }

    function cyclePowerProfile() {
        const profiles = powerProfiles.profiles;
        if (!profiles || profiles.length <= 0)
            return ;

        const current = profiles.indexOf(powerProfiles.activeProfile);
        const next = profiles[(Math.max(0, current) + 1) % profiles.length];
        powerProfiles.setProfile(next);
    }

    function powerProfileIcon() {
        if (powerProfiles.activeProfile === "performance")
            return "battery-profile-performance";

        if (powerProfiles.activeProfile === "power-saver")
            return "battery-profile-powersave";

        return "battery-profile-balanced";
    }

    function powerProfileTitle() {
        if (powerProfiles.activeProfile === "performance")
            return i18n("Performance");
        if (powerProfiles.activeProfile === "power-saver")
            return i18n("Saver");
        return i18n("Balanced");
    }

    function batteryText() {
        if (!batteryControl.hasInternalBatteries)
            return batteryControl.pluggedIn ? i18n("AC") : i18n("Power");

        return batteryControl.percent + "%";
    }

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.status: hasActivity ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus
    Plasmoid.title: i18n("Dynamic Island")
    // The tooltip belongs to the pill, not to the invisible widget.
    toolTipMainText: ""
    toolTipSubText: ""
    preferredRepresentation: fullRepresentation

    fullRepresentation: HostPlaceholder {
        editing: root.plasmaEditMode
        inPanel: root.inPanel
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Reset Island Position")
            icon.name: "edit-undo"
            onTriggered: root.resetPosition()
        }
    ]

    IslandMover {
        id: islandMover

        screens: root.screens
        homeScreen: root.hostScreenName
        savedText: Plasmoid.configuration.islandPosition
        pillWidth: root.islandWidth
        pillHeight: root.islandHeight
        copyReady: dragWindow.onScreen
        onPhaseChanged: {
            if (phase === "landing")
                pillWindow.requestDrawn();
            else if (phase === "")
                Qt.callLater(windowPositionTimer.reopenPill);

        }
        onPositionChosen: (text) => {
            Plasmoid.configuration.islandPosition = text;
        }
    }

    // Plasma restores where the widget sits a moment after creating it.
    Timer {
        interval: 600
        running: !islandMover.placed && root.screens.length > 0 && root.width > 0
        onTriggered: root.placeAtHost()
    }

    // KWin rearranges windows some time after the screens or panels have changed, so the
    // island is put back once shortly afterwards and once more when things have calmed down.
    // A new panel would cover the pill, so then its window is opened again on top.
    Timer {
        id: windowPositionTimer

        property bool again: false
        property bool panelsChanged: false

        function reopenPill() {
            // While the island is open or being moved, this waits until it is done.
            if (!panelsChanged || root.dialogVisible || islandMover.lifted)
                return ;

            panelsChanged = false;
            pillWindow.reopen();
        }

        function startOver() {
            again = true;
            interval = 400;
            restart();
        }

        onTriggered: {
            pillWindow.holdPosition();
            popupWindow.holdPosition();
            if (again) {
                again = false;
                interval = 1200;
                restart();
            } else {
                reopenPill();
            }
        }
    }

    FullScreenWatch {
        id: fullScreenWatch

        screen: islandMover.screen
        watching: Plasmoid.configuration.hideInFullScreen
    }

    PillWindow {
        id: pillWindow

        app: root
        controller: activityController
        mover: islandMover
        wanted: islandMover.placed && !root.hiddenForFullScreen
        shown: !root.panelHidden
        replaced: dragWindow.onScreen && islandMover.phase !== "landing"
        onDrawn: root.pillDrawn()
    }

    DragWindow {
        id: dragWindow

        app: root
        controller: activityController
        mover: islandMover
    }

    PopupWindow {
        id: popupWindow

        app: root
        place: root.popupPlace
        content: popupComponent
        onDrawn: root.popupDrawn()
    }

    NotificationManager.Notifications {
        id: notifications

        limit: 8
        showNotifications: true
        showJobs: true
        // Keep Plasma popup history visible in Dynamic Island after the system
        // popup times out or is hidden. Closing it here still calls close().
        showExpired: true
        showDismissed: true
        sortMode: NotificationManager.Notifications.SortByDate
        sortOrder: Qt.DescendingOrder
        groupMode: NotificationManager.Notifications.GroupDisabled
    }

    KeyboardLayout.KeyboardLayout {
        id: keyboardLayout

        property bool announcementReady: false

        Component.onCompleted: Qt.callLater(function() {
            keyboardLayout.announcementReady = true;
        })
        onLayoutChanged: {
            if (announcementReady)
                root.announceKeyboardLayout();
        }
    }

    Activities.ActivityController {
        id: activityController

        providers: [
            Activities.ActivityProvider {
                key: "keyboard"
                active: root.keyboardAnnouncementActive
                priority: 350
                title: root.keyboardLayoutLongName
                subtitle: root.keyboardLayoutDisplayName
                autoCloseMs: root.ongoingPopupDurationMs
                visualComponent: keyboardVisualComponent
                expandedComponent: keyboardExpandedComponent
            },
            Activities.ActivityProvider {
                key: "job"
                active: root.jobActivityEnabled && root.hasJobs
                priority: 300
                title: root.jobTitle(root.activeJobRow())
                subtitle: root.jobText(root.activeJobRow())
                progressVisible: root.jobPercentage(root.activeJobRow()) >= 0
                progressTo: 100
                progressValue: Math.max(0, root.jobPercentage(root.activeJobRow()))
                progressAccent: "#42d77d"
                autoCloseMs: root.ongoingPopupDurationMs
                visualComponent: jobVisualComponent
                compactComponent: jobCompactComponent
                expandedComponent: jobExpandedComponent
            },
            Activities.ActivityProvider {
                key: "notice"
                active: root.notificationActivityEnabled && root.hasNotifications
                priority: root.notificationUrgency(root.notificationLatestRow()) >= 2 ? 400 : 200
                title: root.notificationTitle(root.notificationLatestRow())
                subtitle: root.notificationBody(root.notificationLatestRow())
                artwork: root.notificationMainImage(root.notificationLatestRow())
                autoCloseMs: root.notificationPopupDurationMs
                visualComponent: noticeVisualComponent
                compactComponent: notificationCompactComponent
                expandedComponent: notificationActivityPage
            },
            Activities.ActivityProvider {
                key: "media"
                active: root.mediaActivityEnabled && root.hasPlayer
                priority: 100
                title: root.hasPlayer ? root.player.track || root.player.identity || "Media" : "Media"
                subtitle: root.hasPlayer ? root.player.artist || root.player.album || root.player.identity || "" : ""
                artwork: root.hasPlayer ? root.player.artUrl : ""
                progressVisible: root.hasPlayer && root.player.length > 0
                progressTo: Math.max(1, root.hasPlayer ? root.player.length : 1)
                progressValue: root.hasPlayer ? root.player.position : 0
                progressAccent: "#5ac8fa"
                mediaControlsVisible: root.hasPlayer
                autoCloseMs: root.ongoingPopupDurationMs
                visualComponent: mediaVisualComponent
                compactComponent: musicCompactComponent
                expandedComponent: musicExpandedComponent
            },
            Activities.ActivityProvider {
                key: "idle"
                active: true
                priority: 0
                title: i18n("Control Center")
                subtitle: i18n("Brightness, audio, network, power")
                autoCloseMs: root.ongoingPopupDurationMs
                visualComponent: idleVisualComponent
                expandedComponent: activityPage
            }
        ]
    }

    Mpris.Mpris2Model {
        id: mprisModel

        onCurrentPlayerChanged: {
            root.mediaPlayerRevision++;
            root.bump("media");
        }
    }

    Instantiator {
        id: mediaPlayerInstantiator

        model: Mpris.MultiplexerModel {}
        onObjectAdded: root.mediaPlayerRevision++
        onObjectRemoved: root.mediaPlayerRevision++

        delegate: QtObject {
            readonly property var playerContainer: model.container
            readonly property int playbackStatus: model.playbackStatus
            readonly property string track: model.track || ""
            readonly property string artist: model.artist || ""
            readonly property string album: model.album || ""
            readonly property string artUrl: model.artUrl || ""
            readonly property real length: root.finiteNumber(model.length, 0)
            readonly property string identity: model.identity || ""
            readonly property string desktopEntry: model.desktopEntry || ""
            readonly property bool canControl: model.canControl || false
            readonly property bool canPlay: model.canPlay || false
            readonly property bool canPause: model.canPause || false

            onPlaybackStatusChanged: {
                root.mediaPlayerRevision++;
                root.bump("media");
            }
            onTrackChanged: {
                root.mediaPlayerRevision++;
                root.bump("media");
            }
            onArtistChanged: root.mediaPlayerRevision++
            onAlbumChanged: root.mediaPlayerRevision++
            onArtUrlChanged: root.mediaPlayerRevision++
            onLengthChanged: root.mediaPlayerRevision++
            onIdentityChanged: root.mediaPlayerRevision++
        }
    }

    Brightness.ScreenBrightnessControl {
        id: screenBrightness

        isSilent: true
    }

    Instantiator {
        model: screenBrightness.displays

        delegate: QtObject {
            required property int index
            required property string displayName
            required property int brightness
            required property int maxBrightness

            function syncIfPrimary() {
                if (index === 0)
                    root.syncScreenBrightnessDisplay(displayName, brightness, maxBrightness);
            }

            Component.onCompleted: syncIfPrimary()
            onBrightnessChanged: syncIfPrimary()
            onMaxBrightnessChanged: syncIfPrimary()
            onDisplayNameChanged: syncIfPrimary()
        }
    }

    Timer {
        id: screenBrightnessSettleTimer

        interval: 900
        repeat: false
        onTriggered: {
            root.screenBrightnessVisualPinned = false;
            root.screenBrightnessVisualPercent = root.screenBrightnessPercent();
        }
    }

    Brightness.KeyboardBrightnessControl {
        id: keyboardBrightness

        isSilent: true
    }

    PowerProfilesControl {
        id: powerProfiles

        isSilent: true
    }

    BatteryControlModel {
        id: batteryControl
    }

    PlasmaNM.EnabledConnections {
        id: enabledConnections
    }

    PlasmaNM.Handler {
        id: networkHandler
    }

    Plasma5Support.DataSource {
        id: executable

        function exec(cmd) {
            if (cmd)
                connectSource(cmd);

        }

        engine: "executable"
        onNewData: (sourceName, data) => {
            const stdout = root.commandStdout(data);
            const out = root.cleanText(stdout);
            if (sourceName === "whoami")
                root.systemUsername = out;
            else if (sourceName === "hostname")
                root.systemHostname = out;
            else if (sourceName === root.accountIconCommand)
                root.profileImageUrl = out.length > 0 ? (out.indexOf("file:") === 0 ? out : "file://" + out) : "";
            else if (sourceName === "bluetoothctl show") {
                root.bluetoothAvailable = root.parseBluetoothAvailable(stdout);
                root.bluetoothAdapterName = root.parseBluetoothAdapterName(stdout);
                root.bluetoothPowered = out.indexOf("Powered: yes") !== -1;
            }
            else if (sourceName === "bluetoothctl devices Connected")
                root.bluetoothDevicesText = root.parseBluetoothDevices(stdout);
            else if (sourceName === root.wifiScanCommand)
                root.wifiNetworks = NetworkState.parseWifi(stdout);
            else if (sourceName === root.networkStatusCommand)
                root.networkDevices = NetworkState.parseDevices(stdout);
            else if (sourceName === root.networkIpCommand)
                root.networkAddresses = NetworkState.parseAddresses(stdout);
            else if (sourceName === root.kdeConnectCommand)
                root.kdeConnectDevicesText = root.parseKdeConnectDevices(stdout);

            disconnectSource(sourceName);
        }
    }

    Component.onCompleted: {
        root.ensureControlLayout();
        root.refreshSystemState();
        root.lastUnreadNotificationsCount = notifications.unreadNotificationsCount;
        root.lastActiveJobsCount = notifications.activeJobsCount;
    }

    Connections {
        function onPlaybackStatusChanged() {
            root.bump("media");
        }

        function onTrackChanged() {
            root.bump("media");
        }

        target: root.player
    }

    Connections {
        function onRowsInserted(parent, first, last) {
            root.notificationRevision++;
            let hasInsertedNotice = false;
            let hasInsertedJob = false;
            for (let row = first; row <= last; ++row) {
                const type = root.rowValue(row, NotificationManager.Notifications.TypeRole, NotificationManager.Notifications.NoType);
                if (type === NotificationManager.Notifications.JobType)
                    hasInsertedJob = true;
                else if (type === NotificationManager.Notifications.NotificationType)
                    hasInsertedNotice = true;
            }
            if (hasInsertedJob)
                root.bump("job");
            else if (hasInsertedNotice)
                root.bump("notice");
        }

        function onRowsRemoved(parent, first, last) {
            root.notificationRevision++;
        }

        function onDataChanged(topLeft, bottomRight, roles) {
            root.notificationRevision++;
        }

        function onModelReset() {
            root.notificationRevision++;
        }

        function onActiveJobsCountChanged() {
            const count = notifications.activeJobsCount;
            if (count > root.lastActiveJobsCount)
                root.bump("job");
            root.lastActiveJobsCount = count;
        }

        function onUnreadNotificationsCountChanged() {
            const count = notifications.unreadNotificationsCount;
            if (count > root.lastUnreadNotificationsCount)
                root.bump("notice");
            root.lastUnreadNotificationsCount = count;
        }

        target: notifications
    }

    Timer {
        id: activityPopupTimer

        interval: activityController.autoCloseMsFor(root.activityPopupMode)
        repeat: false
        onTriggered: {
            if (root.popupMode === "activity")
                root.closeIsland();

        }
    }

    Timer {
        id: keyboardAnnouncementLifetimeTimer

        interval: root.ongoingPopupDurationMs + 420
        repeat: false
        onTriggered: root.keyboardAnnouncementActive = false
    }

    // Only needed if a window never draws, for example because its screen is off.
    Timer {
        id: handoverTimer

        interval: 600
        onTriggered: root.handover === "opening" ? root.popupDrawn() : root.pillDrawn()
    }

    Timer {
        id: bluetoothRefreshTimer

        interval: 900
        repeat: false
        onTriggered: {
            executable.exec("bluetoothctl show");
            executable.exec("bluetoothctl devices Connected");
        }
    }

    Timer {
        // Connectivity is only shown in the control center. Avoid running
        // subprocesses in the background while the island is idle.
        interval: 30000
        repeat: true
        running: root.dialogVisible && root.popupMode === "control"
        triggeredOnStart: false
        onTriggered: root.refreshConnectivityState()
    }

    Timer {
        id: wifiRefreshTimer

        interval: 900
        repeat: false
        onTriggered: root.refreshWifiNetworks()
    }

    Timer {
        id: positionTimer

        interval: 1000
        running: root.hasPlayer && root.isPlaying
        repeat: true
        onTriggered: {
            if (root.player && root.player.updatePosition)
                root.player.updatePosition();

        }
    }

    Component {
        id: idleVisualComponent

        MaskedArtwork {
            mode: "idle"
        }
    }

    Component {
        id: mediaVisualComponent

        MaskedArtwork {
            artworkSource: root.hasPlayer ? root.player.artUrl : ""
            mode: "media"
            progress: root.activityProgressValue("media") / Math.max(1, root.activityProgressTo("media"))
            playing: root.isPlaying
        }
    }

    Component {
        id: jobVisualComponent

        MaskedArtwork {
            mode: "job"
            progress: root.activityProgressValue("job") / Math.max(1, root.activityProgressTo("job"))
            playing: !root.jobIsSuspended(root.activeJobRow())
        }
    }

    Component {
        id: keyboardVisualComponent

        Rectangle {
            radius: Math.min(width, height) / 2
            color: "#1b1b25"
            border.color: "#3d3d50"
            border.width: 1

            PlasmaLabel {
                anchors.centerIn: parent
                text: root.keyboardLayoutShortName.toUpperCase()
                color: "#e2e2ed"
                font.pixelSize: Math.max(8, Math.min(11, parent.height * 0.42))
                font.weight: Font.Bold
            }
        }
    }

    Component {
        id: noticeVisualComponent

        Activities.NotificationVisual {
            source: root.notificationAppIcon(root.notificationLatestRow())
            fallbackSource: "notifications"
            fallbackColor: root.notificationAccent(root.notificationLatestRow())
        }
    }

    Component {
        id: notificationActivityPage

        Activities.NotificationExpanded {
            app: root
        }
    }

    Component {
        id: musicCompactComponent

        Activities.MusicCompact {
            app: root
        }
    }

    Component {
        id: musicExpandedComponent

        Activities.MusicExpanded {
            app: root
        }
    }

    Component {
        id: notificationCompactComponent

        Activities.NotificationCompact {
            app: root
        }
    }

    Component {
        id: jobCompactComponent

        Activities.JobCompact {
            app: root
        }
    }

    Component {
        id: jobExpandedComponent

        Activities.JobExpanded {
            app: root
        }
    }

    Component {
        id: keyboardExpandedComponent

        Activities.KeyboardLayoutExpanded {
            app: root
        }
    }

    Component {
        id: popupComponent

        MouseArea {
            id: popupRoot

            property real morph: root.islandOpen ? 1 : 0
            onMorphChanged: {
                if (morph === 0)
                    root.islandCollapsed();

            }
            readonly property real contentOpacity: Math.max(0, Math.min(1, (morph - 0.42) / 0.58))
            readonly property real compactOpacity: Math.max(0, Math.min(1, (0.34 - morph) / 0.34))
            readonly property real collapsedWidth: root.islandWidth
            readonly property real collapsedHeight: root.islandHeight
            readonly property real panelWidth: collapsedWidth + (root.popupWidth - collapsedWidth) * morph
            readonly property real panelHeight: collapsedHeight + (root.popupHeight - collapsedHeight) * morph
            readonly property real panelRadius: collapsedHeight / 2 + (root.popupRadius - collapsedHeight / 2) * morph
            readonly property real panelX: root.popupPlace.pillX * (1 - morph)
            readonly property real panelY: root.popupPlace.pillY * (1 - morph)

            implicitWidth: root.popupWidth
            implicitHeight: root.popupHeight
            width: root.popupWidth
            height: root.popupHeight
            Layout.minimumWidth: root.popupWidth
            Layout.maximumWidth: root.popupWidth
            Layout.preferredWidth: root.popupWidth
            Layout.minimumHeight: root.popupHeight
            Layout.maximumHeight: root.popupHeight
            Layout.preferredHeight: root.popupHeight
            hoverEnabled: true
            focus: root.popupAcceptsFocus
            acceptedButtons: Qt.LeftButton
            Accessible.role: Accessible.Grouping
            Accessible.name: i18n("Dynamic Island")
            Accessible.description: root.primaryText() + ". " + root.secondaryText()
            Keys.onPressed: (event) => {
                if (event.key !== Qt.Key_Escape)
                    return ;

                if (root.controlDragActive || root.controlResizeActive)
                    root.resetControlInteractionState();
                else if (root.controlEditMode)
                    root.cancelControlEdit();
                else
                    root.closeIsland();

                event.accepted = true;
            }
            onClicked: (mouse) => {
                root.closeIsland();
                mouse.accepted = true;
            }
            opacity: 1

            Rectangle {
                id: popupShadow

                x: popupRoot.panelX
                y: popupRoot.panelY
                width: popupRoot.panelWidth
                height: popupRoot.panelHeight
                radius: popupRoot.panelRadius
                color: "#050507"
                opacity: 0
            }

            Rectangle {
                id: contentPanel

                x: popupShadow.x
                y: popupShadow.y
                width: popupShadow.width
                height: popupShadow.height
                radius: popupShadow.radius
                color: "#050507"
                border.color: "#202027"
                border.width: 1
                clip: true

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton
                    enabled: root.islandOpen
                    propagateComposedEvents: true
                    onClicked: (mouse) => {
                        root.closeIsland();
                        mouse.accepted = false;
                    }
                }

                Loader {
                    anchors.fill: parent
                    anchors.margins: root.popupMode === "control" ? 14 : 12
                    opacity: popupRoot.contentOpacity
                    visible: opacity > 0
                    sourceComponent: root.popupMode === "control" ? controlCenterPage : activityController.expandedComponentFor(root.popupActivityMode())
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    anchors.topMargin: 4
                    anchors.bottomMargin: 4
                    spacing: 5
                    opacity: popupRoot.compactOpacity
                    visible: opacity > 0

                    Rectangle {
                        Layout.preferredWidth: root.compactArtworkSize
                        Layout.preferredHeight: root.compactArtworkSize
                        color: "transparent"

                        Loader {
                            anchors.fill: parent
                            sourceComponent: activityController.visualComponentFor(root.popupActivityMode())
                        }

                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        Loader {
                            anchors.fill: parent
                            active: root.hasActivity
                            sourceComponent: activityController.compactComponentFor(root.popupActivityMode())
                        }

                    }

                    Rectangle {
                        visible: !root.hasActivity
                        Layout.preferredWidth: 5
                        Layout.preferredHeight: 5
                        radius: 3
                        color: "#27272d"
                    }

                }

            }

            Behavior on morph {
                NumberAnimation {
                    duration: 340
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: [0.2, 0.82, 0.18, 1, 1, 1]
                }

            }

        }

    }

    Component {
        id: activityPage

        RowLayout {
            anchors.fill: parent
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 58
                Layout.preferredHeight: 58
                radius: 16
                color: "transparent"

                MaskedArtwork {
                    anchors.fill: parent
                    artworkSource: root.activityArtworkFor(root.popupActivityMode())
                    cornerRadius: 16
                    glyphSize: 32
                    mode: root.popupActivityMode()
                    progress: root.activityProgressValue(root.popupActivityMode()) / Math.max(1, root.activityProgressTo(root.popupActivityMode()))
                    playing: root.popupActivityMode() === "media" ? root.isPlaying : root.popupActivityMode() === "job" ? !root.jobIsSuspended(root.activeJobRow()) : false
                }

            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: root.primaryTextFor(root.popupActivityMode())
                    color: "#ffffff"
                    font.pixelSize: 13
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: root.secondaryTextFor(root.popupActivityMode())
                    color: "#9d9da7"
                    font.pixelSize: 10
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                ProgressBar {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 6
                    visible: root.activityProgressVisible(root.popupActivityMode())
                    from: 0
                    to: root.activityProgressTo(root.popupActivityMode())
                    value: root.activityProgressValue(root.popupActivityMode())
                    accent: root.activityProgressAccent(root.popupActivityMode())
                }

            }

            RowLayout {
                visible: root.activityShowsMediaControls(root.popupActivityMode())
                spacing: 6

                IslandButton {
                    iconName: "media-skip-backward"
                    compact: true
                    tooltipText: i18n("Previous")
                    enabled: root.player && root.player.canGoPrevious
                    onClicked: root.mediaPrevious()
                }

                IslandButton {
                    iconName: root.isPlaying ? "media-playback-pause" : "media-playback-start"
                    compact: true
                    emphasized: true
                    tooltipText: root.isPlaying ? i18n("Pause") : i18n("Play")
                    enabled: root.player && (root.player.canPlay || root.player.canPause)
                    onClicked: root.mediaPlayPause()
                }

                IslandButton {
                    iconName: "media-skip-forward"
                    compact: true
                    tooltipText: i18n("Next")
                    enabled: root.player && root.player.canGoNext
                    onClicked: root.mediaNext()
                }

            }

        }

    }

    Component {
        id: controlModuleCardDelegate

        ControlCenterModuleCard {
            anchors.fill: parent
            app: root
            hostItem: popupWindow.host
            notificationsSource: notifications
            batterySource: batteryControl
            connectionsSource: enabledConnections
            screenBrightnessSource: screenBrightness
            keyboardBrightnessSource: keyboardBrightness
            powerProfilesSource: powerProfiles
        }
    }

    Component {
        id: controlCenterPage

        ControlCenterEditor {
            app: root
            hostItem: popupWindow.host
            moduleCardDelegate: controlModuleCardDelegate
        }
    }

    component MaskedArtwork: Item {
        id: maskedArtwork

        property var artworkSource: ""
        property real cornerRadius: height / 2
        property string mode: "idle"
        property real progress: 0
        property bool playing: false
        property real glyphSize: width * 0.74
        readonly property bool hasArtworkSource: artworkSource && artworkSource.toString().length > 0
        readonly property bool hasArtwork: hasArtworkSource && maskedImage.status === Image.Ready

        Rectangle {
            anchors.fill: parent
            radius: maskedArtwork.cornerRadius
            color: "#101015"
        }

        Image {
            id: maskedImage

            anchors.fill: parent
            source: maskedArtwork.hasArtworkSource ? maskedArtwork.artworkSource : ""
            fillMode: Image.PreserveAspectCrop
            visible: maskedArtwork.hasArtwork
            layer.enabled: visible

            layer.effect: MultiEffect {
                maskEnabled: true
                maskSpreadAtMax: 1
                maskSpreadAtMin: 1
                maskThresholdMin: 0.5

                maskSource: ShaderEffectSource {

                    sourceItem: Rectangle {
                        width: maskedImage.width
                        height: maskedImage.height
                        radius: maskedArtwork.cornerRadius
                        color: "#ffffff"
                    }

                }

            }

        }

        IslandGlyph {
            anchors.centerIn: parent
            width: maskedArtwork.glyphSize
            height: width
            mode: maskedArtwork.mode
            progress: maskedArtwork.progress
            playing: maskedArtwork.playing
            visible: !maskedArtwork.hasArtwork
        }

    }

}
