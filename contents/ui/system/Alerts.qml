import QtQuick

// Short messages about things that just happened: the charger, a low battery, a Bluetooth
// device, the power mode. One at a time, the newest.
Item {
    id: alerts

    required property Power power
    required property Bluetooth bluetooth

    property bool watching: true
    // "good", "attention" or "trouble"
    property string mood: "good"
    property string glyph: ""
    property string title: ""
    property string subtitle: ""
    property string shortText: ""
    // A ring around the symbol, from 0 to 1, or -1 for none.
    property real progress: -1
    readonly property bool showing: timer.running

    signal raised()

    function raise(alert, seconds) {
        if (watching && settled)
            tell(alert, seconds);

    }

    // The answer to something the user has just done, so it doesn't depend on the settings.
    function tell(alert, seconds) {
        mood = alert.mood ?? "good";
        glyph = alert.glyph;
        title = alert.title;
        subtitle = alert.subtitle ?? "";
        shortText = alert.shortText ?? "";
        progress = alert.progress ?? -1;
        timer.interval = seconds * 1000;
        timer.restart();
        raised();
    }

    function dismiss() {
        timer.stop();
    }

    function raiseBattery(alert, seconds) {
        raise(Object.assign({
            "shortText": i18nc("a percentage", "%1%", power.percent),
            "progress": power.percent / 100
        }, alert), seconds);
    }

    // 20 percent, and once more at 10.
    readonly property int step: !power.hasBattery || power.pluggedIn ? 3 : power.percent <= 10 ? 1 : power.percent <= 20 ? 2 : 3
    property int lastStep: 3

    onStepChanged: Qt.callLater(compareStep)

    function compareStep() {
        if (step < lastStep)
            raiseBattery({
                "mood": "trouble",
                "glyph": "battery",
                "title": i18n("Battery low"),
                "subtitle": i18n("%1% left. Plug in soon.", power.percent)
            }, 10);

        lastStep = step;
    }

    Connections {
        function onPluggedInChanged() {
            if (!alerts.power.hasBattery)
                return ;

            alerts.raiseBattery(alerts.power.pluggedIn ? {
                "glyph": "bolt",
                "title": i18n("Charging"),
                "subtitle": i18n("Battery at %1%", alerts.power.percent)
            } : {
                "mood": alerts.power.low ? "trouble" : "attention",
                "glyph": "battery",
                "title": i18n("On battery"),
                "subtitle": i18n("%1% left", alerts.power.percent)
            }, 4);
        }

        function onProfileChanged() {
            alerts.raise({
                "glyph": alerts.power.profileGlyph,
                "title": alerts.power.profileTitle,
                "subtitle": i18n("Power mode")
            }, 3);
        }

        target: alerts.power
    }

    Connections {
        function onConnected(name, address) {
            alerts.raise({
                "glyph": "bluetooth",
                "title": name,
                "subtitle": i18n("Connected"),
                "shortText": i18n("Connected")
            }, 4);
        }

        target: alerts.bluetooth
    }

    // Everything reports its first values shortly after the start.
    property bool settled: false

    Timer {
        interval: 3000
        running: true
        onTriggered: {
            alerts.lastStep = alerts.step;
            alerts.settled = true;
        }
    }

    Timer {
        id: timer
    }
}
