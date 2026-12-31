import QtQuick
import ".."
import "../pill"
import "../theme"

// How long the plain timer shall run: one of the usual times starts it at once, or any other
// with the buttons, the wheel or the number keys.
Item {
    id: page

    required property var app
    property int minutes: Math.max(1, Math.min(limit, app.setupMinutes))

    // For when the island goes on in another window.
    onMinutesChanged: app.setupMinutes = minutes

    readonly property int limit: 1440
    // What has been typed so far.
    property string typed: ""
    // Counted from when the page opens, that is close enough.
    readonly property string endsAt: Qt.locale().toString(new Date(Date.now() + minutes * 60000), Qt.locale().timeFormat(Locale.ShortFormat))

    function change(up) {
        typed = "";
        const step = minutes < 10 || minutes === 10 && !up ? 1 : 5;
        minutes = Math.max(1, Math.min(limit, up ? (Math.floor(minutes / step) + 1) * step : (Math.ceil(minutes / step) - 1) * step));
    }

    // Typed or changed with the arrow keys: there is no field that a screen reader could read.
    Timer {
        id: spoken

        interval: 500
        onTriggered: page.app.say([i18np("%1 minute", "%1 minutes", page.minutes)])
    }

    function start(length) {
        app.startTimer(length);
    }

    focus: true
    Accessible.role: Accessible.Grouping
    Accessible.name: i18n("Timer")
    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
            change(event.key === Qt.Key_Up);
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            start(minutes);
        } else if (event.key === Qt.Key_Backspace) {
            typed = typed.slice(0, -1);
            minutes = Math.max(1, Number(typed));
        } else if (/^[0-9]$/.test(event.text)) {
            typed = (typed + event.text).replace(/^0+/, "").slice(0, 4);
            minutes = Math.max(1, Math.min(limit, Number(typed)));
        } else {
            return ;
        }
        if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter)
            spoken.restart();

        event.accepted = true;
    }

    // The wheel changes the time here, not the volume.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: (wheel) => volumeWheel.scroll(wheel)
    }

    VolumeWheel {
        id: volumeWheel

        onStep: (up) => page.change(up)
    }

    Glyph {
        id: symbol

        x: Theme.padding + Theme.px(4)
        y: Theme.px(14) + (Theme.px(40) - height) / 2
        name: "timer"
        size: Theme.px(26)
        color: Theme.accent
    }

    Column {
        anchors.left: symbol.right
        anchors.leftMargin: Theme.px(14)
        anchors.right: buttons.left
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: symbol.verticalCenter

        PlasmaLabel {
            width: parent.width
            text: i18np("%1 minute", "%1 minutes", page.minutes)
            color: Theme.text
            font.pixelSize: Theme.fontLarge
            font.weight: Font.DemiBold
            font.features: ({
                "tnum": 1
            })
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            text: i18n("Ends at %1", page.endsAt)
            color: Theme.textMuted
            font.pixelSize: Theme.fontBody
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    Row {
        id: buttons

        anchors.right: parent.right
        anchors.rightMargin: Theme.padding
        anchors.verticalCenter: symbol.verticalCenter
        spacing: Theme.px(6)

        IslandButton {
            glyph: "minus"
            enabled: page.minutes > 1
            tooltipText: i18n("Less")
            Accessible.description: i18np("%1 minute", "%1 minutes", page.minutes)
            onClicked: page.change(false)
        }

        IslandButton {
            glyph: "plus"
            enabled: page.minutes < page.limit
            tooltipText: i18n("More")
            Accessible.description: i18np("%1 minute", "%1 minutes", page.minutes)
            onClicked: page.change(true)
        }

        IslandButton {
            glyph: "play"
            emphasized: true
            tooltipText: i18n("Start")
            Accessible.description: i18np("%1 minute", "%1 minutes", page.minutes)
            onClicked: page.start(page.minutes)
        }
    }

    Row {
        id: usual

        readonly property var times: [5, 10, 15, 30]

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: focusing.top
        anchors.leftMargin: Theme.padding
        anchors.rightMargin: Theme.padding
        anchors.bottomMargin: Theme.px(8)
        spacing: Theme.px(8)

        Repeater {
            model: usual.times

            TextButton {
                required property int modelData

                width: (usual.width - (usual.times.length - 1) * usual.spacing) / usual.times.length
                text: i18np("%1 min", "%1 min", modelData)
                onClicked: page.start(modelData)
            }
        }
    }

    // Work and breaks, which have a length of their own in the settings.
    Row {
        id: focusing

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.padding
        anchors.bottomMargin: Theme.px(14)
        spacing: Theme.px(8)

        Repeater {
            model: [
                {
                    "kind": "focus",
                    "glyph": "focus",
                    "text": i18nc("a timer: Focus, 25 min", "%1, %2 min", i18n("Focus"), page.app.focusTimer.focusMinutes)
                },
                {
                    "kind": "break",
                    "glyph": "cup",
                    "text": i18nc("a timer: Focus, 25 min", "%1, %2 min", i18n("Break"), page.app.focusTimer.breakMinutes)
                }
            ]

            TextButton {
                required property var modelData

                width: (focusing.width - focusing.spacing) / 2
                glyph: modelData.glyph
                text: modelData.text
                onClicked: page.app.startFocus(modelData.kind)
            }
        }
    }
}
