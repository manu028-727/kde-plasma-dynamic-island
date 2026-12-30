import QtQuick
import ".."
import "../activities" as Activities
import "../pill"
import "../theme"

// The pill as it will be while nothing is going on, with invented values.
Rectangle {
    id: preview

    // As in the settings.
    required property string mode
    required property string leftThing
    required property string rightThing
    readonly property bool black: mode === "black" || mode === "hover" && !pointer.hovered

    Accessible.ignored: true
    implicitWidth: idle.pillWidth
    implicitHeight: Theme.pillHeight
    radius: height / 2
    color: Theme.island
    border.color: Theme.islandEdge
    border.width: 1
    clip: true

    HoverHandler {
        id: pointer
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Theme.slideDuration
            easing.type: Easing.InOutCubic
        }
    }

    PillContent {
        anchors.fill: parent
        app: pretend
        opacity: parent.implicitWidth >= idle.pillWidth - 2 ? 1 : 0
    }

    Activities.IdleActivity {
        id: idle

        app: pretend
        black: preview.black
    }

    QtObject {
        id: pretend

        readonly property var settings: ({
            "idleMode": preview.mode,
            "idleLeft": preview.leftThing,
            "idleRight": preview.rightThing
        })
        readonly property var activities: ({
            "providerByKey": () => idle
        })
        readonly property var island: ({
            "pillWidth": idle.pillWidth
        })
        readonly property var clock: {
            const now = new Date(2026, 0, 14, 14, 5);
            return {
                "now": now,
                "time": Qt.locale().toString(now, Qt.locale().timeFormat(Locale.ShortFormat)),
                "date": Qt.locale().toString(now, i18nc("a short date, as in Mon 28 Dec", "ddd d MMM"))
            };
        }
        readonly property var power: ({
            "hasBattery": true,
            "percent": 82,
            "low": false,
            "pluggedIn": false,
            "description": ""
        })
        readonly property var kdeConnect: ({
            "devices": [{
                "type": "phone",
                "reachable": true,
                "charging": false
            }],
            "chargeOf": () => 64
        })
        readonly property var bluetooth: ({
            "paired": [{
                "connected": true,
                "battery": 70,
                "glyph": "headphones"
            }]
        })
        readonly property var audio: ({
            "available": true,
            "muted": false,
            "percent": 45
        })
        readonly property var keyboardLayouts: ({
            "count": 2,
            "shortName": "it"
        })
        readonly property var session: ({
            "face": ""
        })
    }
}
