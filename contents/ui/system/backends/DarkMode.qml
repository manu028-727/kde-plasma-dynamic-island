import QtQuick
import org.kde.plasma.private.brightnesscontrolplugin as Brightness

QtObject {
    // The module is older than this type, which came with Plasma 6.7.
    readonly property bool supported: Brightness.DarkModeControl !== undefined
    readonly property bool dark: supported && Brightness.DarkModeControl.darkMode

    function toggle() {
        if (supported)
            Brightness.DarkModeControl.darkMode = !Brightness.DarkModeControl.darkMode;
    }
}
