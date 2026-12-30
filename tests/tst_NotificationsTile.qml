import QtQuick
import QtTest
import "../contents/ui"
import "../contents/ui/controlcenter"

Item {
    id: testRoot

    width: 420
    height: 420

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
        id: fake

        property var all: []
        readonly property var kept: all
        readonly property int count: all.length
        readonly property string statusText: count + " in all"
        property var opened: []
        property var touched: []
        // Those that have something to open.
        property var openable: []

        function isNew(one) {
            return one.fresh && !touched.includes(one.key);
        }

        function touch(key) {
            touched = touched.concat(key);
        }

        function rowOf(key) {
            return all.findIndex((one) => one.key === key);
        }

        function entryOf(key) {
            return all[rowOf(key)] ?? null;
        }

        function title(row) {
            return "Title " + (all[row]?.key ?? "");
        }

        function body(row) {
            return "Text";
        }

        function appName(row) {
            return all[row]?.name ?? "";
        }

        function appIcon(row) {
            return "mail-message";
        }

        function image(row) {
            return null;
        }

        function accent(row) {
            return "#f8d66d";
        }

        function ageOf(row, now) {
            return row >= 0 ? "5 min" : "";
        }

        function isCritical(row) {
            return false;
        }

        function isClosable(row) {
            return row >= 0;
        }

        function replyOf(row) {
            return all[row]?.reply ? { "label": "Reply" } : null;
        }

        function actions(row) {
            return [];
        }

        function open(row) {
            const key = all[row].key;
            if (!openable.includes(key))
                return false;

            opened = opened.concat(key);
            return true;
        }

        function closeAll(keys) {
            all = all.filter((one) => !keys.includes(one.key));
        }
    }

    QtObject {
        id: fakeApp

        readonly property var notifications: fake
        readonly property var clock: ({ "now": new Date() })
        readonly property var settings: ({ "notificationImagesEnabled": true })
        readonly property var layout: ({ "editing": false })
        property var looked: []
        property var said: []

        function say(parts) {
            said = said.concat(parts.join(" "));
        }

        function lookAt(key) {
            looked = looked.concat(key);
        }
    }

    Component {
        id: tileComponent

        NotificationsTile {
            app: fakeApp
            width: 400
            height: 300
        }
    }

    TestCase {
        id: testCase

        property var tile: null

        name: "NotificationsTile"
        when: windowShown

        function one(key, app, more) {
            return Object.assign({ "key": key, "app": app, "service": "", "name": app.toUpperCase(), "fresh": false }, more);
        }

        function init() {
            fake.opened = [];
            fake.touched = [];
            fake.openable = ["m1"];
            fakeApp.looked = [];
            fakeApp.said = [];
            fake.all = [one("c1", "chat", { "fresh": true, "reply": true }), one("m1", "mail"), one("c2", "chat"), one("c3", "chat"), one("s1", "software")];
            tile = createTemporaryObject(tileComponent, testRoot);
            waitForRendering(tile);
        }

        function rows() {
            const found = [];
            const look = (item) => {
                if (item instanceof NotificationRow && item.visible)
                    found.push(item);

                Array.from(item.children).forEach(look);
            };
            look(tile);
            return found;
        }

        function test_groups() {
            compare(rows().map((row) => [row.title, row.count]), [["Title c1", 3], ["Title m1", 1], ["Title s1", 1]]);
            compare([tile.title, tile.badge], ["Notifications", 5]);
            mouseClick(rows()[0], 60, 20);
            compare([tile.title, tile.openGroup], ["CHAT", "chat"]);
            compare(rows().map((row) => row.key), ["c1", "c2", "c3"]);
            // Back to all of them.
            tile.actions[1].run();
            compare(rows().length, 3);
        }

        function test_clickingOne() {
            mouseClick(rows()[1], 60, 20);
            compare([fake.opened, fakeApp.looked], [["m1"], []]);
            // Nothing to open: at least all of its text.
            mouseClick(rows()[2], 60, 20);
            compare([fake.opened, fakeApp.looked], [["m1"], ["s1"]]);
            compare(fake.touched, ["m1", "s1"]);
        }

        // Being read must not move it, or the click goes to another one.
        function test_readingDoesNotChangeTheOrder() {
            fake.all = [one("s1", "software", { "fresh": true }), one("m1", "mail", { "fresh": true }), one("m2", "mail", { "fresh": true })];
            waitForRendering(tile);
            mouseClick(rows()[0], 60, 20);
            compare(fakeApp.looked, ["s1"]);
            compare(rows().map((row) => row.key), ["s1", "m1"]);
        }

        function test_dismissingAGroup() {
            rows()[0].dismissed(false);
            tryVerify(() => fake.all.map((one) => one.key).join() === "m1,s1", 1000);
            tile.actions[0].run();
            tryCompare(fake, "count", 0, 1000);
            compare(rows().length, 0);
        }

        function test_dismissingInsideAGroup() {
            tile.enter("chat", false);
            tile.actions[0].run();
            tryVerify(() => fake.all.map((one) => one.key).join() === "m1,s1", 1000);
            // It is empty, so all the others are back.
            compare([tile.title, rows().length], ["Notifications", 2]);
            tryCompare(tile, "openGroup", "");
        }

        function test_keyboard() {
            rows()[0].forceActiveFocus();
            keyClick(Qt.Key_Return);
            tryVerify(() => rows()[0].activeFocus && tile.openGroup === "chat");
            tryCompare(fakeApp, "said", ["Title c1 Text"]);
            fakeApp.said = [];
            keyClick(Qt.Key_Delete);
            tryVerify(() => fake.count === 4 && rows()[0].activeFocus);
            compare(rows()[0].key, "c2");
            // The last one in the group goes, and the focus stays in the list.
            keyClick(Qt.Key_Delete);
            tryVerify(() => fake.count === 3 && rows()[0].activeFocus);
            keyClick(Qt.Key_Delete);
            tryVerify(() => tile.openGroup === "" && rows()[0].activeFocus);
        }

        // Closing the control center right after a click doesn't bring it back.
        function test_dismissedWhileClosing() {
            rows()[1].dismissed(false);
            compare(fake.count, 5);
            tile.destroy();
            tryVerify(() => fake.count === 4 && !fake.all.some((one) => one.key === "m1"), 1000);
        }

        function offsets() {
            return rows().map((row) => row.transform.length > 0 ? Math.round(row.transform[0].y) : 0);
        }

        // The rows stay, and slide from where their content was.
        function test_sliding() {
            wait(20);
            const kept = rows();
            fake.all = fake.all.filter((one) => one.key !== "m1");
            // The last one was in the third place and is in the second now.
            const pitch = tile.rowHeight + tile.rowGap;
            compare(rows().map((row) => row.key), ["c1", "s1"]);
            verify(rows()[1] === kept[1]);
            verify(offsets()[0] === 0 && offsets()[1] > 0 && offsets()[1] <= pitch, offsets());
            tryVerify(() => offsets()[1] === 0, 1000);
            // A new one on top pushes the others down, and fades in.
            fake.all = [one("n1", "news", { "fresh": true })].concat(fake.all);
            compare(rows().map((row) => row.key), ["n1", "c1", "s1"]);
            verify(rows()[0].opacity < 0.1 && offsets()[1] < 0 && offsets()[2] < 0, rows().map((row) => row.opacity) + " " + offsets());
            tryVerify(() => rows()[0].opacity === 1 && offsets().every((offset) => offset === 0), 1500);
        }

        // Turning the page isn't a movement.
        function test_turningThePage() {
            fake.all = Array.from({ "length": 12 }, (none, i) => one("x" + i, "app" + i));
            wait(700);
            tile.first = rows().length;
            verify(rows().every((row) => row.opacity === 1) && offsets().every((offset) => offset === 0));
        }

        function test_moreThanFit() {
            fake.all = Array.from({ "length": 12 }, (none, i) => one("x" + i, "app" + i));
            waitForRendering(tile);
            const fit = rows().length;
            verify(fit >= 3 && fit < 12);
            compare(tile.remaining, 12 - fit);
            tile.first = fit;
            compare(rows()[0].key, "x" + fit);
        }
    }
}
