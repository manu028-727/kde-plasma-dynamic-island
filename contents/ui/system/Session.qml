import QtQuick
import org.kde.coreaddons as KCoreAddons

// Who is logged in, leaving the session, and opening System Settings.
Item {
    id: session

    required property Commands commands

    readonly property string userName: user.loginName
    readonly property string hostName: user.host
    readonly property url face: user.faceIconUrl

    readonly property var leaveCommands: ({
        "lock": "loginctl lock-session",
        "logout": "qdbus6 org.kde.Shutdown /Shutdown logout",
        "sleep": "systemctl suspend",
        "hibernate": "systemctl hibernate",
        "reboot": "systemctl reboot",
        "shutdown": "systemctl poweroff"
    })
    readonly property var settingsCommands: ({
        "all": "systemsettings",
        "appearance": "kcmshell6 kcm_lookandfeel",
        "audio": "pavucontrol",
        "bluetooth": "kcmshell6 kcm_bluetooth",
        "display": "kcmshell6 kcm_kscreen",
        "kdeconnect": "kdeconnect-app",
        "network": "kcmshell6 kcm_networkmanagement",
        "notifications": "kcmshell6 kcm_notifications",
        "power": "kcmshell6 kcm_powerdevilprofilesconfig"
    })

    // The session is locked or about to end.
    signal leaving()

    function leave(how) {
        commands.run(leaveCommands[how]);
        leaving();
    }

    function openSettings(page) {
        commands.run(settingsCommands[page]);
    }

    KCoreAddons.KUser {
        id: user
    }
}
