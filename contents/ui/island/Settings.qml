import QtQuick
import org.kde.plasma.plasmoid

// The user's settings, within the limits of the settings page.
QtObject {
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
