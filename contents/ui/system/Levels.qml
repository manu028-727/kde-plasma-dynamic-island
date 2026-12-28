import QtQuick

// Notices when the volume, the microphone or a brightness changes, whoever changed it, and
// says so for a moment.
Item {
    id: levels

    required property Audio audio
    required property Brightness brightness
    required property Microphone microphone
    required property Media media

    property bool watching: true
    // "volume", "microphone", "brightness", "keyboard" or "player": the one that changed last.
    property string kind: "volume"
    readonly property bool showing: timer.running

    readonly property bool muted: kind === "volume" ? audio.muted || audio.percent === 0 : kind === "microphone" ? microphone.muted || microphone.percent === 0 : false
    readonly property int percent: {
        switch (kind) {
        case "microphone":
            return microphone.percent;
        case "brightness":
            return brightness.percent;
        case "keyboard":
            return brightness.keyboardPercent;
        case "player":
            return media.volumePercent;
        default:
            return audio.percent;
        }
    }
    // Of the bar. It only makes room for more than 100% when there is more.
    readonly property real ratio: muted ? 0 : percent / (percent > 100 ? audio.maximum : 100)
    readonly property string text: muted ? i18n("Muted") : percent + "%"
    readonly property string title: {
        switch (kind) {
        case "microphone":
            return i18n("Microphone");
        case "brightness":
            return i18n("Brightness");
        case "keyboard":
            return i18n("Keyboard brightness");
        case "player":
            return media.identity || i18n("Media player");
        default:
            return i18n("Volume");
        }
    }
    readonly property string glyph: {
        switch (kind) {
        case "microphone":
            return muted ? "mic-off" : "mic";
        case "brightness":
            return "brightness";
        case "keyboard":
            return "keyboard";
        case "player":
            return "music";
        default:
            return muted ? "speaker-off" : percent < 45 ? "speaker-low" : "speaker";
        }
    }

    signal changed()

    function show(which) {
        if (!watching)
            return ;

        kind = which;
        timer.restart();
        changed();
    }

    // One value of one device. Another device, or the first value of all, is not a change.
    component Watch: QtObject {
        property string kind
        property var device: null
        property string value: ""
        property var lastDevice: null
        property string lastValue: ""

        onDeviceChanged: Qt.callLater(compare)
        onValueChanged: Qt.callLater(compare)

        function compare() {
            const isChange = device && device === lastDevice && value !== lastValue && levels.settled;
            lastDevice = device;
            lastValue = value;
            if (isChange)
                levels.show(kind);

        }
    }

    readonly property list<QtObject> watches: [
        Watch {
            kind: "volume"
            device: levels.audio.sink
            value: levels.audio.percent + (levels.audio.muted ? " muted" : "")
        },
        Watch {
            kind: "microphone"
            device: levels.microphone.source
            value: levels.microphone.percent + (levels.microphone.muted ? " muted" : "")
        },
        Watch {
            kind: "brightness"
            device: levels.brightness.available && levels.brightness.maximum > 0 ? levels.brightness : null
            value: levels.brightness.percent
        },
        Watch {
            kind: "keyboard"
            device: levels.brightness.keyboardAvailable ? levels.brightness.keyboard : null
            value: levels.brightness.keyboardPercent
        }
    ]

    // Everything reports its first values shortly after the start.
    property bool settled: false

    Timer {
        interval: 3000
        running: true
        onTriggered: levels.settled = true
    }

    Timer {
        id: timer

        interval: 1600
    }
}
