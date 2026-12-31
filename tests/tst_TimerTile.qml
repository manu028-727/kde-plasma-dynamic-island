import QtQuick
import QtTest
import "../contents/ui/controlcenter"
import "../contents/ui/system"

// The tile for both timers, with real ones.
Item {
    id: testRoot

    width: 420
    height: 300

    function i18n(text, ...values) {
        return values.reduce((result, value, i) => result.replace("%" + (i + 1), value), text);
    }

    function i18nc(context, text, ...values) {
        return i18n(text, ...values);
    }

    function i18np(one, many, count) {
        return (count === 1 ? one : many).replace("%1", count);
    }

    QtObject {
        id: fakeApp

        readonly property FocusTimer focusTimer: FocusTimer {
        }
        readonly property FocusTimer plainTimer: FocusTimer {
            plain: true
        }
        readonly property var layout: ({ "editing": false })
        property int asked: 0

        function setTimer() {
            asked++;
        }

        function startTimer(minutes) {
            plainTimer.startPlain(minutes);
        }
    }

    Component {
        id: tileComponent

        TimerTile {
            app: fakeApp
            width: 200
            height: 96
        }
    }

    TestCase {
        property var tile: null

        name: "TimerTile"
        when: windowShown

        function initTestCase() {
            failOnWarning(/.*/);
        }

        function init() {
            fakeApp.focusTimer.stop();
            fakeApp.plainTimer.stop();
            fakeApp.asked = 0;
            tile = createTemporaryObject(tileComponent, testRoot);
        }

        function texts(actions) {
            return actions.map((action) => action.text);
        }

        function test_nothingSet() {
            compare([tile.title, tile.glyph, tile.active, tile.progress], ["Timer", "timer", false, -1]);
            compare(texts(tile.actions.length > 0 ? tile.actions : tile.choices)[0], "Focus for 25 minutes");
            tile.triggered();
            compare(fakeApp.asked, 1);
        }

        function test_oneOfThem() {
            fakeApp.focusTimer.start("focus");
            compare([tile.title, tile.glyph, tile.active, tile.both], ["Focus", "hands", true, false]);
            verify(tile.progress > 0.99);
            tile.triggered();
            verify(fakeApp.focusTimer.paused);
            compare(tile.glyph, "pause");
            fakeApp.focusTimer.stop();
            fakeApp.startTimer(5);
            compare([tile.title, tile.glyph, tile.subtitle], ["Timer", "timer", "5 min"]);
        }

        // Both at once: the one that is over first, and a way to the other one.
        function test_both() {
            fakeApp.focusTimer.start("focus");
            fakeApp.startTimer(5);
            verify(tile.both);
            compare(tile.timer, fakeApp.plainTimer);
            const all = texts(tile.actions.concat(tile.choices));
            verify(all.includes("Show the other timer"));
            tile.turning.run();
            compare(tile.timer, fakeApp.focusTimer);
            tile.triggered();
            verify(fakeApp.focusTimer.paused);
            verify(fakeApp.plainTimer.running);
            // With only one left, that is the one.
            fakeApp.focusTimer.stop();
            compare([tile.timer, tile.turned], [fakeApp.plainTimer, false]);
        }

        function test_stopping() {
            fakeApp.focusTimer.start("focus");
            fakeApp.startTimer(5);
            compare(tile.stopText(fakeApp.focusTimer), "Stop the focus timer");
            compare(tile.stopText(fakeApp.plainTimer), "Stop the plain timer");
            tile.stopping(fakeApp.plainTimer).run();
            compare([fakeApp.plainTimer.active, fakeApp.focusTimer.active], [false, true]);
            compare(tile.stopText(fakeApp.focusTimer), "Stop the timer");
        }
    }
}
