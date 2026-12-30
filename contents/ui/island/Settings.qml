import QtQuick
import org.kde.plasma.plasmoid

// The user's settings, within the limits of the settings page.
QtObject {
    readonly property real islandSize: within(Plasmoid.configuration.islandSizePercent, 75, 150, 100) / 100
    readonly property real textSize: within(Plasmoid.configuration.textSizePercent, 80, 130, 100) / 100
    readonly property real transparency: within(Plasmoid.configuration.transparencyPercent, 0, 50, 0) / 100
    readonly property bool hideInFullScreen: Plasmoid.configuration.hideInFullScreen !== false
    readonly property bool hideWhenIdle: Plasmoid.configuration.hideWhenIdle === true
    // While nothing is going on: "hover", "show" or "black".
    readonly property string idleMode: ["show", "black"].includes(Plasmoid.configuration.idleMode) ? Plasmoid.configuration.idleMode : "hover"
    readonly property string idleLeft: Plasmoid.configuration.idleLeft
    readonly property string idleRight: Plasmoid.configuration.idleRight

    // The accent: "island", "plasma" for the one of the desktop, or "custom".
    readonly property string accentSource: ["plasma", "custom"].includes(Plasmoid.configuration.accentSource) ? Plasmoid.configuration.accentSource : "island"
    readonly property color accentColor: Plasmoid.configuration.accentColor
    readonly property bool accentFromMusic: Plasmoid.configuration.accentFromMusic === true

    // The heading of the control center, with the pencil beside it.
    readonly property bool controlCenterTitle: Plasmoid.configuration.controlCenterTitle === true
    // The most of the screen's height that it may take.
    readonly property real controlCenterShare: within(Plasmoid.configuration.controlCenterMaxPercent, 40, 100, 80) / 100

    readonly property bool levelActivityEnabled: Plasmoid.configuration.levelActivityEnabled !== false
    readonly property bool alertActivityEnabled: Plasmoid.configuration.alertActivityEnabled !== false
    readonly property bool microphoneDotEnabled: Plasmoid.configuration.microphoneDotEnabled !== false
    readonly property bool cameraSignEnabled: Plasmoid.configuration.cameraSignEnabled !== false
    readonly property bool dropToSendEnabled: Plasmoid.configuration.dropToSendEnabled !== false
    readonly property bool timerSoundEnabled: Plasmoid.configuration.timerSoundEnabled !== false
    readonly property int timerMinutes: within(Plasmoid.configuration.timerMinutes, 1, 1440, 10)
    // An island that doesn't show something must not take Plasma's pop-up for it away.
    readonly property bool replaceNotificationPopups: Plasmoid.configuration.replaceNotificationPopups === true && notificationActivityEnabled
    readonly property bool replaceLevelPopups: Plasmoid.configuration.replaceLevelPopups === true && levelActivityEnabled
    readonly property bool unreadDotEnabled: Plasmoid.configuration.unreadDotEnabled !== false
    // The bubble, for the second of two things that go on.
    readonly property bool bubbleEnabled: Plasmoid.configuration.bubbleEnabled !== false
    readonly property string bubbleSide: Plasmoid.configuration.bubbleSide === "left" ? "left" : "right"

    function bubbleAllows(key) {
        const names = {
            "media": "bubbleMedia",
            "job": "bubbleJobs",
            "timer": "bubbleTimer",
            "plainTimer": "bubbleTimer"
        };
        return !names[key] || Plasmoid.configuration[names[key]] !== false;
    }

    readonly property int focusMinutes: within(Plasmoid.configuration.focusMinutes, 1, 180, 25)
    readonly property int breakMinutes: within(Plasmoid.configuration.breakMinutes, 1, 60, 5)

    readonly property bool mediaActivityEnabled: Plasmoid.configuration.mediaActivityEnabled !== false
    readonly property bool notificationActivityEnabled: Plasmoid.configuration.notificationActivityEnabled !== false
    readonly property bool jobActivityEnabled: Plasmoid.configuration.jobActivityEnabled !== false
    readonly property bool keyboardLayoutActivityEnabled: Plasmoid.configuration.keyboardLayoutActivityEnabled !== false

    readonly property bool notificationImagesEnabled: Plasmoid.configuration.notificationShowImages !== false
    readonly property int notificationBodyCharacters: within(Plasmoid.configuration.notificationBodyCharacterLimit, 40, 1000, 240)
    readonly property int notificationBodyLines: within(Plasmoid.configuration.notificationBodyLineLimit, 1, 6, 3)
    readonly property int notificationPopupMs: within(Plasmoid.configuration.notificationPopupDurationSeconds, 2, 15, 4) * 1000
    readonly property int ongoingPopupMs: within(Plasmoid.configuration.ongoingPopupDurationSeconds, 2, 15, 3) * 1000

    function within(value, minimum, maximum, fallback) {
        const number = Number(value);
        return Math.max(minimum, Math.min(maximum, isFinite(number) ? Math.round(number) : fallback));
    }
}
