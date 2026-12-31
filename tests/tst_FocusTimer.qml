import QtQuick
import QtTest
import "../contents/ui/system"

Item {
    id: testRoot

    // Plasma normally provides these to every applet component.
    function i18n(text, first) {
        return first === undefined ? text : text.replace("%1", first);
    }

    function i18np(singular, plural, count) {
        return (count === 1 ? singular : plural).replace("%1", count);
    }

    Component {
        id: timerComponent

        FocusTimer {
            focusMinutes: 25
            breakMinutes: 5
        }
    }

    Component {
        id: spyComponent

        SignalSpy {
        }
    }

    TestCase {
        name: "FocusTimer"

        property FocusTimer timer
        property SignalSpy finished
        property SignalSpy saves

        function initTestCase() {
            failOnWarning(/.*/);
        }

        function create(properties) {
            timer = createTemporaryObject(timerComponent, testRoot, properties || {});
            finished = createTemporaryObject(spyComponent, testRoot, { "target": timer, "signalName": "finished" });
            saves = createTemporaryObject(spyComponent, testRoot, { "target": timer, "signalName": "saveRequested" });
        }

        function saved() {
            return saves.signalArguments[saves.count - 1][0];
        }

        function test_plainOne() {
            create({ "plain": true });
            timer.startPlain(12);
            compare([timer.running, timer.kind, timer.title, timer.leftText, timer.lengthMinutes], [true, "plain", "Timer", "12 min", 12]);
            const text = saved();
            timer.finish();
            compare([timer.over, timer.title, timer.detail], [true, "Time is up", "12 minutes are over"]);
            // It goes on after a restart, and stays a plain one.
            create({ "plain": true, "savedText": text });
            compare([timer.running, timer.kind, timer.lengthMinutes], [true, "plain", 12]);
            timer.startPlain(0);
            compare(timer.lengthMinutes, 1);
            timer.startPlain(99999);
            compare(timer.lengthMinutes, 1440);
        }

        // Both end at the same moment, and nobody loses the other's signal.
        function test_twoAtOnce() {
            create();
            const focus = timer;
            const focusDone = finished;
            create({ "plain": true });
            for (const one of [focus, timer]) {
                one.start("focus");
                one.length = 60;
                one.endsAt = Date.now() + 60;
                one.now = Date.now();
            }
            tryCompare(focusDone, "count", 1, 2000);
            tryCompare(finished, "count", 1, 2000);
            compare([focus.over, timer.over], [true, true]);
        }

        function test_startAndStop() {
            create();
            compare([timer.active, timer.progress], [false, 0]);
            timer.start("focus");
            compare([timer.running, timer.leftText, timer.title], [true, "25 min", "Focus"]);
            verify(timer.progress > 0.99);
            timer.stop();
            compare([timer.active, saved()], [false, ""]);
            timer.start("break");
            compare([timer.leftText, timer.title], ["5 min", "Break"]);
        }

        function test_pauseKeepsWhatIsLeft() {
            create();
            timer.start("focus");
            timer.endsAt = Date.now() + 90500;
            timer.togglePause();
            const left = timer.remaining;
            verify(Math.abs(left - 90500) < 200);
            wait(150);
            compare([timer.paused, timer.remaining, timer.leftText], [true, left, "2 min"]);
            timer.addMinutes(5);
            compare(timer.remaining, left + 300000);
            timer.togglePause();
            verify(timer.running && Math.abs(timer.remaining - left - 300000) < 100);
        }

        function test_lastMinuteCountsSeconds() {
            create();
            timer.start("focus");
            timer.endsAt = Date.now() + 42500;
            timer.now = Date.now();
            compare(timer.leftText, "0:43");
            compare(timer.clock(61000), "1:01");
        }

        function test_runsOutOnce() {
            create();
            timer.start("focus");
            timer.endsAt = Date.now() + 200;
            timer.now = Date.now();
            tryCompare(timer, "over", true, 1500);
            wait(100);
            compare([finished.count, timer.title, JSON.parse(saved()).state], [1, "Time is up", "over"]);
        }

        function test_goesOnAfterARestart() {
            create();
            timer.start("break");
            const text = saved();
            create({ "savedText": text });
            compare([timer.running, timer.kind], [true, "break"]);
            verify(Math.abs(timer.remaining - 300000) < 1000);
        }

        // The clock may have been set back since, and the file may be damaged.
        function test_neverMoreThanAllOfIt() {
            const saved = (length, left) => JSON.stringify({ "kind": "focus", "state": "running", "length": length, "endsAt": Date.now() + left, "left": 0 });
            // On a slow computer, some time goes by while it is made.
            create({ "savedText": saved(600000, 7200000), "now": Date.now() - 50 });
            compare(timer.phase, "running");
            verify(timer.remaining <= 600000, timer.remaining);
            create({ "savedText": saved(1e300, 1e300) });
            compare(timer.phase, "");
            create({ "plain": true });
            timer.startPlain(1440);
            for (let i = 0; i < 400; ++i)
                timer.addMinutes(5);
            verify(timer.length <= timer.longest);
        }

        function test_endedWhileTheComputerWasOff() {
            const ended = (ago) => JSON.stringify({ "kind": "focus", "state": "running", "length": 60000, "endsAt": Date.now() - ago, "left": 0 });
            create({ "savedText": ended(60000) });
            tryCompare(timer, "over", true, 1000);
            // Nobody wants to hear about yesterday's.
            create({ "savedText": ended(86400000) });
            compare(timer.active, false);
        }

        function test_damagedValuesAreIgnored_data() {
            return ["x", "{", "null", "7", "{}", '{"state":"running"}', '{"state":"dancing","length":1,"endsAt":9e15}', '{"state":"running","length":-5,"endsAt":9e15}'].map((text) => ({ "tag": text, "text": text }));
        }

        function test_damagedValuesAreIgnored(data) {
            create({ "savedText": data.text });
            compare(timer.active, false);
        }
    }
}
