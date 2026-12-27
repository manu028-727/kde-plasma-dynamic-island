import QtQuick
import org.kde.plasma.private.brightnesscontrolplugin

// Plasma 6.1 or later. In 6.1 "screen" is a single value; from 6.2 on it has a list of displays.
QtObject {
    readonly property ScreenBrightnessControl screen: ScreenBrightnessControl {
        isSilent: true
    }
    readonly property KeyboardBrightnessControl keyboard: KeyboardBrightnessControl {
        isSilent: true
    }
}
