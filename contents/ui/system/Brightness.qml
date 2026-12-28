import QtQuick

// The brightness of the first screen and of the keyboard, and the light or dark appearance.
Item {
    id: control

    readonly property var screen: controls.item?.screen ?? null
    readonly property bool available: screen?.isBrightnessAvailable ?? false
    readonly property int percent: !available ? 0 : wanted >= 0 ? wanted : reported

    // While the slider is dragged, the display answers late and in between values. Until it
    // has caught up, the wanted value is what counts.
    property int wanted: -1
    readonly property int reported: maximum > 0 ? Math.round(value / maximum * 100) : 0
    readonly property var display: displays.count > 0 ? displays.objectAt(0) : null
    readonly property int value: display?.brightness ?? screen?.brightness ?? 0
    readonly property int maximum: display?.maxBrightness ?? screen?.brightnessMax ?? 0

    readonly property var keyboard: controls.item?.keyboard ?? null
    readonly property bool keyboardAvailable: (keyboard?.isBrightnessAvailable ?? false) && keyboard.brightnessMax > 0

    readonly property int keyboardPercent: keyboardAvailable ? Math.round(keyboard.brightness / keyboard.brightnessMax * 100) : 0

    readonly property bool darkModeAvailable: darkMode.item?.supported ?? false
    readonly property bool dark: darkMode.item?.dark ?? false

    onReportedChanged: {
        if (Math.abs(reported - wanted) <= 1)
            wanted = -1;

    }

    function setPercent(value) {
        if (!available || maximum <= 0)
            return ;

        wanted = Math.max(0, Math.min(100, Math.round(value)));
        settleTimer.restart();
        const target = Math.round(maximum * wanted / 100);
        if (display)
            screen.setBrightness(display.displayName, target);
        else
            screen.brightness = target;
    }

    function toggleKeyboard() {
        if (keyboardAvailable)
            keyboard.brightness = keyboard.brightness <= keyboard.brightnessMax * 0.2 ? keyboard.brightnessMax : 0;
    }

    function toggleDark() {
        darkMode.item?.toggle();
    }

    Timer {
        id: settleTimer

        interval: 900
        onTriggered: control.wanted = -1
    }

    Instantiator {
        id: displays

        model: control.screen?.displays ?? null

        delegate: QtObject {
            required property string displayName
            required property int brightness
            required property int maxBrightness
        }
    }

    Optional {
        id: controls

        backend: "Brightness"
    }

    Optional {
        id: darkMode

        backend: "DarkMode"
    }
}
