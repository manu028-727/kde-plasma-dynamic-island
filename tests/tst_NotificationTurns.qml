import QtQuick
import QtTest
import "../contents/ui/system"

// Plasma's notifications are played by this test, and so is the island.
Item {
    id: testRoot

    Component {
        id: centerComponent

        QtObject {
            id: center

            property var all: []
            property int revision: 0
            property bool inCharge: true
            property double readUntil: 0
            property var touched: []
            property var welcomed: []
            property var ended: []
            readonly property var none: ({ "apps": [], "services": [] })
            property var rules: ({ "popupsOff": none, "historyOff": none, "quietOff": none, "lowPopups": true, "lowHistory": false, "criticalInQuiet": true })
            readonly property var kept: {
                revision;
                return all.filter((one) => !one.brief);
            }

            signal arrived(var one)
            signal removed()

            function add(key, more) {
                const one = Object.assign({ "key": key, "app": "", "service": "", "name": "App " + key, "critical": false, "low": false, "brief": false, "duringQuiet": false, "expired": false, "job": false, "time": Date.now(), "timeout": -1 }, more);
                all = [one].concat(all.filter((other) => other.key !== key));
                revision++;
                arrived(one);
            }

            function remove(key) {
                all = all.filter((one) => one.key !== key);
                revision++;
                removed();
            }

            function rowOf(key) {
                revision;
                return all.findIndex((one) => one.key === key);
            }

            function entryOf(key) {
                return all[rowOf(key)] ?? null;
            }

            function isNew(one) {
                return one.time > readUntil && !touched.includes(one.key);
            }

            function touch(key) {
                touched = touched.concat(key);
            }

            function markRead() {
                readUntil = Date.now();
                touched = [];
            }

            function timeoutOf(key) {
                return entryOf(key)?.timeout ?? -1;
            }

            function welcome(key) {
                welcomed = welcomed.concat(key);
            }

            function endAll(keys) {
                ended = ended.concat(keys.filter((key) => key !== "" && !entryOf(key)?.critical));
            }

            function appName(row) {
                return all[row]?.name ?? "";
            }

            function title(row) {
                return all[row]?.key ?? "";
            }

            function body(row) {
                return "";
            }
        }
    }

    Component {
        id: turnsComponent

        NotificationTurns {
            id: turns

            property bool islandOpen: false
            property var shown: []

            function i18n(text, ...values) {
                return values.reduce((result, value, i) => result.replace("%" + (i + 1), value), text);
            }

            function i18np(one, many, count) {
                return (count === 1 ? one : many).replace("%1", count);
            }

            usualMs: 400
            onScreen: islandOpen && !listOpen
            onOpened: {
                shown = shown.concat(queue.now);
                islandOpen = true;
            }
            onOver: islandOpen = false
        }
    }

    TestCase {
        id: testCase

        property var center: null
        property var turns: null

        name: "NotificationTurns"
        when: windowShown

        function init() {
            center = createTemporaryObject(centerComponent, testRoot);
            turns = createTemporaryObject(turnsComponent, testRoot, { "center": center });
        }

        function test_shownThenOnlyInTheList() {
            center.add("a");
            compare([turns.key, turns.islandOpen, center.ended.length], ["a", true, 0]);
            tryCompare(turns, "islandOpen", false, 1000);
            compare([turns.key, center.ended, center.kept.length, turns.unread], ["", ["a"], 1, 1]);
            compare(center.welcomed, ["a"]);
            // Opening the list and closing it again.
            turns.listOpen = true;
            compare(turns.unread, 1);
            turns.listOpen = false;
            compare(turns.unread, 0);
        }

        function test_aCriticalOneStays() {
            center.add("!", { "critical": true });
            tryCompare(turns, "islandOpen", false, 1000);
            compare([turns.key, turns.pinned, center.ended.length], ["!", ["!"], 0]);
            // It is in the pill, so there is no dot for it.
            compare(turns.unread, 0);
            center.add("a");
            compare(turns.key, "a");
            tryCompare(turns, "islandOpen", false, 1000);
            compare(turns.key, "!");
            center.remove("!");
            compare(turns.key, "");
        }

        function test_severalTakeTurns() {
            center.add("a");
            center.add("b");
            center.add("!", { "critical": true });
            tryCompare(turns, "islandOpen", false, 3000);
            compare(turns.shown, ["a", "!", "b"]);
            compare(center.ended, ["a", "b"]);
        }

        function test_tooManyAreSummedUp() {
            for (const key of ["a", "b", "c", "d", "e"])
                center.add(key);
            tryCompare(turns, "summing", true, 1000);
            compare([turns.shown, turns.summedCount], [["a", "summary"], 4]);
            verify(turns.summaryText.endsWith("and 2 more"));
            tryCompare(turns, "islandOpen", false, 1000);
            compare(center.ended, ["a", "b", "c", "d", "e"]);
            compare(turns.key, "");
        }

        function test_notWhileSomebodyReads() {
            center.add("a");
            turns.held = true;
            center.add("b");
            wait(700);
            compare(turns.key, "a");
            turns.held = false;
            tryCompare(turns, "key", "b", 1000);
        }

        // Somebody is writing an answer.
        function test_othersWait() {
            center.add("a");
            turns.held = true;
            turns.receptive = false;
            center.add("b");
            // The answer is sent, and the application takes the notification back.
            center.remove("a");
            compare([turns.key, turns.islandOpen], ["", false]);
            turns.held = false;
            turns.receptive = true;
            tryCompare(turns, "key", "b", 1000);
            compare(turns.shown, ["a", "b"]);
        }

        function test_dismissedDuringItsTurn() {
            center.add("a");
            center.add("b");
            center.remove("a");
            compare([turns.key, turns.islandOpen], ["b", true]);
            center.remove("b");
            compare([turns.key, turns.islandOpen], ["", false]);
        }

        function test_whatTheApplicationAsksFor() {
            center.add("a", { "timeout": 2100 });
            wait(1200);
            compare(turns.key, "a");
            tryCompare(turns, "key", "", 1500);
        }

        function test_somethingNewInTheSameOne() {
            center.add("a");
            wait(250);
            center.add("a");
            wait(250);
            compare(turns.key, "a", "it starts again");
            tryCompare(turns, "key", "", 1000);
            center.add("a");
            compare(turns.key, "a");
        }

        function test_whileTheListIsOpen() {
            turns.listOpen = true;
            center.add("a");
            center.add("!", { "critical": true });
            compare([turns.shown.length, center.ended, center.welcomed.length], [0, ["a"], 2]);
            // The list is opened while some are waiting.
            turns.listOpen = false;
            center.add("b");
            center.add("c");
            turns.listOpen = true;
            compare([turns.key, center.ended], ["", ["a", "b", "c"]]);
        }

        function test_quiet() {
            turns.quiet = true;
            center.add("a");
            center.add("b", { "brief": true });
            compare([turns.shown.length, center.welcomed.length], [0, 0]);
            center.add("!", { "critical": true });
            compare(turns.key, "!");
            tryCompare(turns, "islandOpen", false, 1000);
            // One is worth showing, the other one is nothing any more.
            turns.quiet = false;
            tryCompare(turns, "key", "a", 1000);
        }

        function test_quietWithSeveral() {
            turns.quiet = true;
            for (const key of ["a", "b", "c"])
                center.add(key);
            center.remove("b");
            turns.quiet = false;
            tryCompare(turns, "summing", true, 1000);
            compare([turns.summedCount, turns.summaryText], [2, "During Do not disturb"]);
        }

        // Plasma's own widget says it by itself.
        function test_quietIsNotOurs() {
            center.inCharge = false;
            turns.quiet = true;
            center.add("a");
            center.add("b");
            turns.quiet = false;
            wait(50);
            compare(turns.shown.length, 0);
        }

        // Nothing opens over a full-screen window, not even a critical one, and whether or not the
        // island itself is hidden then.
        function test_nothingOpensOverAFullScreenWindow() {
            center.add("a");
            center.add("b");
            turns.fullScreen = true;
            compare([turns.key, turns.islandOpen, center.ended], ["", false, ["a", "b"]]);
            compare(turns.receptive, true);
            center.add("c");
            center.add("!", { "critical": true });
            wait(600);
            compare([turns.shown, turns.key, turns.islandOpen], [["a"], "", false]);
            // Not after "Do not disturb" either, while the window is still there.
            turns.quiet = true;
            center.add("d");
            turns.quiet = false;
            wait(600);
            compare(turns.shown, ["a"]);
            compare(turns.unread, 5);
            turns.fullScreen = false;
            tryCompare(turns, "key", "!", 1000);
            tryCompare(turns, "summing", true, 1000);
            compare([turns.shown, turns.summedCount], [["a", "!", "summary"], 3]);
            tryCompare(turns, "islandOpen", false, 1000);
            compare(turns.key, "!");
        }

        function test_afterAFullScreenWindow() {
            turns.fullScreen = true;
            center.add("a");
            center.add("b");
            turns.fullScreen = false;
            tryCompare(turns, "summing", true, 1000);
            compare(turns.summaryText, "While a window was full screen");
        }

        function test_openedFromTheList() {
            center.add("a");
            tryCompare(turns, "key", "", 1000);
            turns.look("a");
            compare([turns.key, turns.unread], ["a", 0]);
            // A new one comes meanwhile, and then the other one is back.
            turns.islandOpen = true;
            center.add("b");
            compare(turns.key, "b");
            tryCompare(turns, "key", "a", 1000);
            turns.putAway();
            compare(turns.key, "");
            turns.look("a");
            center.remove("a");
            compare(turns.key, "");
        }

        function test_switchedOff() {
            turns.watching = false;
            center.add("a");
            compare([turns.shown.length, center.kept.length], [0, 1]);
        }

        function test_jobs() {
            center.add("job1", { "job": true });
            compare(turns.key, "job1");
            turns.withJobs = false;
            tryCompare(turns, "key", "", 1000);
            center.add("job2", { "job": true });
            compare(turns.key, "");
        }
    }
}
