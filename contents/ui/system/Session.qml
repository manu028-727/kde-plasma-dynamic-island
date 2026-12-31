import QtQuick
import org.kde.coreaddons as KCoreAddons

// Who is logged in, leaving the session, and opening System Settings.
Item {
    id: session

    required property Commands commands
    required property Clock clock

    // The full name, if there is one.
    readonly property string userName: user.fullName || user.loginName
    readonly property string hostName: user.host
    readonly property url face: user.faceIconUrl

    // When the computer was started, in milliseconds. 0 until it is known.
    property double startedAt: 0
    readonly property string runningText: runningFor(false)
    // Where there is little room.
    readonly property string runningTextShort: runningFor(true)

    function runningFor(roughly) {
        return startedAt > 0 ? i18nc("the computer, %1 is a time like 3 h 20 min", "On for %1", clock.duration(clock.now.getTime() - startedAt, roughly)) : "";
    }

    // Plasma's own way out. Without it, there are the commands below.
    property var control: backend.item
    // Only what this computer can do.
    readonly property var can: ({
        "lock": control?.canLock ?? true,
        "switchUser": control?.canSwitchUser ?? false,
        "logout": control?.canLogout ?? true,
        "sleep": control?.canSuspend ?? true,
        "hibernate": control?.canHibernate ?? true,
        "restart": control?.canReboot ?? true,
        "shutdown": control?.canShutdown ?? true
    })

    readonly property var leaveCommands: ({
        "lock": "loginctl lock-session",
        "logout": "qdbus6 org.kde.Shutdown /Shutdown logout",
        "sleep": "systemctl suspend",
        "hibernate": "systemctl hibernate",
        "restart": "qdbus6 org.kde.Shutdown /Shutdown logoutAndReboot",
        "shutdown": "qdbus6 org.kde.Shutdown /Shutdown logoutAndShutdown"
    })
    readonly property var settingsCommands: ({
        "all": "systemsettings",
        "appearance": "kcmshell6 kcm_lookandfeel",
        "audio": "if command -v pavucontrol; then pavucontrol; else kcmshell6 kcm_pulseaudio; fi",
        "bluetooth": "kcmshell6 kcm_bluetooth",
        "pairing": "bluedevil-wizard",
        "display": "kcmshell6 kcm_kscreen",
        "kdeconnect": "kdeconnect-app",
        "network": "kcmshell6 kcm_networkmanagement",
        "notifications": "kcmshell6 kcm_notifications",
        "power": "kcmshell6 kcm_powerdevilprofilesconfig",
        "user": "kcmshell6 kcm_users"
    })

    // The session is locked or about to end.
    signal leaving()

    function leave(how) {
        if (!can[how])
            return ;

        if (!control)
            commands.run(leaveCommands[how]);
        else if (how === "lock")
            control.lock();
        else if (how === "switchUser")
            control.switchUser();
        else if (how === "logout")
            control.requestLogout();
        else if (how === "sleep")
            control.suspend();
        else if (how === "hibernate")
            control.hibernate();
        else if (how === "restart")
            control.requestReboot();
        else if (how === "shutdown")
            control.requestShutdown();
        leaving();
    }

    // The windows of those that aren't called like their page, "kcm_…".
    readonly property var settingsWindows: ({
        "all": "systemsettings",
        "audio": "org.pulseaudio.pavucontrol",
        "kdeconnect": "org.kde.kdeconnect.app"
    })
    // Finds the windows of applications.
    property var windows: AppWindows {
    }

    // One that is still open, maybe behind others, comes to the front. The command goes on by
    // itself, or it couldn't be run again before its window is closed.
    function openSettings(page) {
        const command = settingsCommands[page];
        const names = [settingsWindows[page], /\bkcm_\w+/.exec(command)?.[0]].filter((name) => name);
        if (!names.some((name) => windows.activate(name)))
            commands.run("{ " + command + "; } >/dev/null 2>&1 &");

    }

    Component.onCompleted: commands.run("cat /proc/uptime", (text) => {
        const seconds = parseFloat(text);
        if (seconds > 0)
            startedAt = Date.now() - seconds * 1000;

    })

    KCoreAddons.KUser {
        id: user
    }

    Optional {
        id: backend

        backend: "SessionControl"
    }
}
