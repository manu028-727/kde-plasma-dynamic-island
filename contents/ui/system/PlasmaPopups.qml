import QtQuick
import org.kde.notificationmanager as NotificationManager

// Switches Plasma's own pop-ups off while the island shows the same things, and puts
// everything back as it was afterwards. Both are off unless the user asks for them.
//
// Notifications: Plasma has no switch for its pop-ups as such, only "Do not disturb". The
// island uses it with an end far in the future, by which it recognises its own.
// Volume, brightness and so on: "Enabled" in the group "OSD" of plasmarc.
Item {
    id: popups

    required property Commands commands

    property bool replaceNotifications: false
    property bool replaceLevels: false
    // What was set before, or "" if nothing has been changed.
    property string previousDoNotDisturb: ""
    property string previousOsdEnabled: ""
    // The widget is being removed. That can be undone for a while.
    property bool leaving: false

    signal previousDoNotDisturbChosen(string text)
    signal previousOsdEnabledChosen(string text)
    // The user ended "Do not disturb" in Plasma, and with it this.
    signal replacementEnded()

    readonly property date ours: new Date(2100, 0, 1)
    readonly property var until: settings.notificationsInhibitedUntil
    readonly property bool isOurs: Boolean(until) && !isNaN(until.getTime()) && until.getFullYear() >= 2100
    // The user, or an application on their behalf, really doesn't want to be disturbed.
    readonly property bool quiet: quietByApplication || quietUntil !== null
    readonly property bool quietByApplication: settings.notificationsInhibitedByApplication
    // When it ends, or null.
    readonly property var quietUntil: !isOurs && Boolean(until) && !isNaN(until.getTime()) && until.getTime() > now ? until : null
    // Moves on when that is over.
    property double now: Date.now()

    // Plasma has its own notification widget, which does what is below by itself.
    property bool alone: false
    // The island shows the notifications and nobody else does.
    readonly property bool replacing: alone || wantsNotifications && isOurs
    readonly property alias plasma: settings
    // Like quiet, but also for what Plasma's settings add to it.
    readonly property bool silent: quiet || (settings.inhibitNotificationsWhenScreensMirrored ?? false) && (settings.screensMirrored ?? false) || (settings.inhibitNotificationsWhenFullscreen ?? false) && (settings.fullscreenFocused ?? false)

    NotificationManager.Settings {
        id: settings
    }

    // ---- "Do not disturb", when Plasma's widget isn't there to follow it ----

    readonly property bool enforces: alone && !leaving && silent

    onEnforcesChanged: Qt.callLater(enforce)

    function enforce() {
        // Plasma's widget is back and sees to it itself.
        if (!alone || !enforces && !enforcedLast) {
            enforcedLast = false;
            return ;
        }
        enforcedLast = enforces;
        // Applications ask for this, and Plasma marks what comes meanwhile.
        NotificationManager.Server.inhibited = enforces;
        const player = sounds.item;
        if (!player)
            return ;

        // The same note that Plasma's widget leaves, so that either can undo it.
        if (enforces && !player.muted) {
            settings.notificationSoundsInhibited = true;
            player.setMuted(true);
        } else if (!enforces && settings.notificationSoundsInhibited) {
            settings.notificationSoundsInhibited = false;
            player.setMuted(false);
        }
        settings.save();
    }

    property bool enforcedLast: false

    Optional {
        id: sounds

        backend: "NotificationSounds"
    }

    // ---- "Do not disturb", as the user wants it ----

    function beQuiet(until) {
        setUntil(until);
    }

    function beLoud() {
        if (quietByApplication)
            settings.revokeApplicationInhibitions();

        if (quietUntil !== null)
            setUntil(wantsNotifications && previousDoNotDisturb !== "" ? ours : undefined);

    }

    Timer {
        // A timer can't wait longer than 24 days at once.
        interval: Math.max(1000, Math.min(2147483647, (popups.quietUntil?.getTime() ?? 0) - popups.now + 500))
        running: popups.quietUntil !== null
        repeat: true
        onTriggered: popups.now = Date.now()
    }

    // ---- Notifications ----

    readonly property bool wantsNotifications: replaceNotifications && !leaving
    property bool completed: false

    onWantsNotificationsChanged: Qt.callLater(updateNotifications)
    Component.onCompleted: {
        completed = true;
        updateNotifications();
        updateLevels();
    }

    function setUntil(date) {
        settings.notificationsInhibitedUntil = date;
        settings.save();
    }

    function updateNotifications() {
        if (!completed)
            return ;

        if (wantsNotifications && previousDoNotDisturb === "") {
            previousDoNotDisturbChosen(until && !isNaN(until.getTime()) && !isOurs ? until.toISOString() : "none");
            setUntil(ours);
        } else if (!wantsNotifications && previousDoNotDisturb !== "") {
            const previous = new Date(previousDoNotDisturb);
            // Only what is still ours, and only back to what has not passed yet.
            if (isOurs)
                setUntil(!isNaN(previous.getTime()) && previous.getTime() > Date.now() ? previous : undefined);

            previousDoNotDisturbChosen("");
        }
    }

    onUntilChanged: {
        now = Date.now();
        Qt.callLater(checkUntil);
    }

    function checkUntil() {
        if (!completed || !wantsNotifications || previousDoNotDisturb === "" || isOurs)
            return ;

        const end = until ? until.getTime() : NaN;
        if (isNaN(end) || end <= Date.now()) {
            // Switched off by hand. That is meant, so the island doesn't switch it on again.
            previousDoNotDisturbChosen("");
            replacementEnded();
        } else {
            // A real one, for a while. Afterwards it is ours again.
            untilTimer.interval = Math.min(2147483647, end - Date.now() + 1000);
            untilTimer.restart();
        }
    }

    Timer {
        id: untilTimer

        onTriggered: {
            if (popups.wantsNotifications && !popups.quiet)
                popups.setUntil(popups.ours);

        }
    }

    // ---- Volume, brightness and so on ----

    readonly property bool wantsLevels: replaceLevels && !leaving

    onWantsLevelsChanged: Qt.callLater(updateLevels)

    // Without --notify where that isn't known yet, as with Plasma 6.2. On its own, because it would
    // be stopped halfway if the widget has just been removed.
    function writeConfig(change) {
        commands.run("{ kwriteconfig6 --notify " + change + " || kwriteconfig6 " + change + "; } >/dev/null 2>&1 &");
    }

    function updateLevels() {
        if (!completed)
            return ;

        const key = "--file plasmarc --group OSD --key Enabled";
        if (wantsLevels && previousOsdEnabled === "") {
            commands.run("kreadconfig6 " + key + " --default unset", (text) => {
                const previous = text.trim();
                previousOsdEnabledChosen(["true", "false"].includes(previous) ? previous : "unset");
                writeConfig(key + " --type bool false");
            });
        } else if (!wantsLevels && previousOsdEnabled !== "") {
            writeConfig(key + (previousOsdEnabled === "unset" ? " --delete" : " --type bool " + previousOsdEnabled));
            previousOsdEnabledChosen("");
        }
    }
}
