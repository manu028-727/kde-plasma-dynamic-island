import QtQuick
import QtTest
import "../contents/ui/activities"
import "../contents/ui/theme"

Item {
    id: testRoot

    function i18nc(context, text, ...values) {
        return values.reduce((result, value, i) => result.replace("%" + (i + 1), value), text);
    }

    // Stands in for main.qml.
    QtObject {
        id: fakeApp

        property bool pointedAt: false
        readonly property QtObject settings: QtObject {
            property string idleMode: "show"
            property string idleLeft: "time"
            property string idleRight: "auto"
        }
        readonly property QtObject clock: QtObject {
            property date now: new Date(2026, 0, 14, 18, 0)
            property string time: "18:00"
            property string date: "Wed 14 Jan"
        }
        readonly property QtObject power: QtObject {
            property bool hasBattery: false
            property int percent: 82
            property bool low: false
            property bool pluggedIn: false
            property string description: "Battery 82%"
        }
        readonly property QtObject kdeConnect: QtObject {
            property var devices: []

            function chargeOf(device) {
                return device.charge;
            }
        }
        readonly property QtObject bluetooth: QtObject {
            property var paired: []
        }
        readonly property QtObject audio: QtObject {
            property bool available: true
            property bool muted: false
            property int percent: 120
        }
        readonly property QtObject keyboardLayouts: QtObject {
            property int count: 1
            property string shortName: "it"
        }
        readonly property QtObject session: QtObject {
            property url face: "file:///face.png"
        }
    }

    IdleActivity {
        id: idle

        app: fakeApp
    }

    GlanceActivity {
        id: glance

        app: fakeApp
    }

    TestCase {
        name: "Idle"

        function initTestCase() {
            failOnWarning(/TypeError|ReferenceError/);
        }

        function init() {
            fakeApp.pointedAt = false;
            fakeApp.settings.idleMode = "show";
            fakeApp.power.hasBattery = false;
            fakeApp.kdeConnect.devices = [];
            fakeApp.bluetooth.paired = [];
            fakeApp.keyboardLayouts.count = 1;
            choose("time", "auto");
        }

        function choose(left, right) {
            fakeApp.settings.idleLeft = left;
            fakeApp.settings.idleRight = right;
            wait(0);
        }

        // What is in the pill: a picture, the text, and what is at the end.
        function shown() {
            return [idle.visualComponent !== null, idle.shownText, idle.trailingComponent !== null ? idle.endText : null];
        }

        // Nothing changes for somebody who updates.
        function test_asBefore() {
            compare(shown(), [false, "18:00", "Wed 14 Jan"]);
            const width = idle.pillWidth;
            fakeApp.power.hasBattery = true;
            compare(shown(), [false, "18:00", "82%"]);
            verify(idle.endHasVisual);
            verify(width > Theme.px(92));
        }

        function test_choices() {
            choose("date", "none");
            compare(shown(), [false, "Wed 14 Jan", null]);
            // The only one is always in the first place.
            choose("none", "volume");
            compare(shown(), [true, "120%", null]);
            compare(idle.things.visual.ring, 1);
            // A ring without a text next to a text: one thing, not two.
            choose("day", "time");
            compare(shown(), [true, "18:00", null]);
            compare(idle.things.visual.ring, 0.75);
            choose("picture", "date");
            compare(shown(), [true, "Wed 14 Jan", null]);
            choose("time", "day");
            compare(shown(), [false, "18:00", ""]);
            verify(idle.trailingWidth > 0);
        }

        function test_whatThereIsnt() {
            for (const name of ["battery", "phone", "headphones", "layout", "nonsense", ""]) {
                choose("time", name);
                compare(shown(), [false, "18:00", null], name);
                choose(name, "time");
                compare(shown(), [false, "18:00", null], name);
            }
            fakeApp.keyboardLayouts.count = 2;
            choose("layout", "none");
            compare(shown(), [false, "IT", null]);
        }

        // One that is there comes before one that was.
        function test_phone() {
            fakeApp.kdeConnect.devices = [{ "type": "desktop", "reachable": true, "charge": 90 }, { "type": "phone", "reachable": false, "charge": 30, "charging": false }];
            choose("time", "phone");
            compare(shown(), [false, "18:00", "30%"]);
            verify(Qt.colorEqual(idle.things.end.color, Theme.textFaint));
            fakeApp.kdeConnect.devices = fakeApp.kdeConnect.devices.concat({ "type": "tablet", "reachable": true, "charge": 12, "charging": false });
            compare(shown()[2], "12%");
            verify(Qt.colorEqual(idle.things.end.color, Theme.coral));
        }

        function test_black() {
            fakeApp.settings.idleMode = "black";
            wait(0);
            compare(shown(), [false, "", null]);
            compare(idle.pillWidth, Theme.px(92));
            // A screen reader and the tooltip still say what time it is.
            compare(idle.title, "18:00");
            fakeApp.pointedAt = true;
            wait(300);
            verify(!glance.active);
        }

        function test_hover() {
            fakeApp.settings.idleMode = "hover";
            wait(0);
            compare(shown(), [false, "", null]);
            // Only passing by.
            fakeApp.pointedAt = true;
            wait(40);
            fakeApp.pointedAt = false;
            wait(200);
            verify(!glance.active);
            fakeApp.pointedAt = true;
            tryVerify(() => glance.active, 500);
            tryCompare(glance, "shownText", "18:00");
            verify(glance.pillWidth > idle.pillWidth);
            fakeApp.pointedAt = false;
            wait(200);
            verify(glance.active);
            tryVerify(() => !glance.active, 800);
        }

        // Always the same width for as long as it shows the same kind of thing.
        function test_widthStays() {
            const width = idle.pillWidth;
            fakeApp.clock.time = "11:11";
            wait(0);
            compare([idle.shownText, idle.pillWidth], ["11:11", width]);
            fakeApp.clock.time = "18:00";
            compare(idle.pillWidth % 2, 0);
        }
    }
}
