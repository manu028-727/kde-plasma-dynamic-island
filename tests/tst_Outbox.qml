import QtQuick
import QtTest
import "../contents/ui"
import "../contents/ui/activities"
import "../contents/ui/system"

Item {
    id: testRoot

    width: 400
    height: 300

    function i18n(text, ...values) {
        return values.reduce((result, value, i) => result.replace("%" + (i + 1), value), text);
    }

    function i18nc(context, text, ...values) {
        return i18n(text, ...values);
    }

    function i18np(one, many, count, ...values) {
        return i18n(count === 1 ? one : many, count, ...values);
    }

    component FakeDevice: QtObject {
        property string deviceId: ""
        property string name: ""
        property string type: "phone"
        property bool reachable: true
        property bool paired: true
        property bool canSend: true
        property bool charging: false
        property int charge: 50
        property var got: []

        function sendFiles(urls) {
            got = got.concat(urls);
        }

        function sendText(text) {
            got = got.concat("text: " + text);
        }
    }

    FakeDevice {
        id: pixel

        deviceId: "a"
        name: "Pixel"
    }

    FakeDevice {
        id: laptop

        deviceId: "b"
        name: "Laptop"
        type: "laptop"
    }

    FakeDevice {
        id: iphone

        deviceId: "c"
        name: "iPhone"
        reachable: false
        canSend: false
    }

    QtObject {
        id: fakeConnect

        property var devices: []
        property bool watches: true

        function deviceById(id) {
            return devices.find((one) => one.deviceId === id) ?? null;
        }

        function chargeOf(device) {
            return device.charge;
        }

        function stateOf(device) {
            return device.charge + "%";
        }

        function refresh() {
        }
    }

    // Says that everything is a file that can be read, except for what is called "folder".
    QtObject {
        id: fakeCommands

        function run(command, answer) {
            answer(command.match(/'[^']*'/g).map((name) => name.includes("folder") ? "0" : "1").join("\n"));
        }
    }

    Component {
        id: outboxComponent

        Outbox {
            property var log: []

            kdeConnect: fakeConnect
            commands: fakeCommands
            onSent: (name, content) => log = log.concat("sent " + titleFor(content) + " to " + name)
            onWaits: (name) => log = log.concat("waits for " + name)
            onGaveUp: (name) => log = log.concat("gave up on " + name)
            onRefused: log = log.concat("refused")
        }
    }

    QtObject {
        id: island

        property string deviceId: ""
    }

    QtObject {
        id: onPixel

        property string deviceId: "a"
    }

    QtObject {
        id: onPhone

        property string deviceId: "c"
    }

    QtObject {
        id: fakeApp

        property var outbox: null
        readonly property var kdeConnect: fakeConnect
    }

    Component {
        id: viewComponent

        SendExpanded {
            app: fakeApp
            columns: 3
            targetHeight: 101
            width: 360
            height: 165
        }
    }

    TestCase {
        name: "Outbox"
        when: windowShown

        property var outbox: null

        function init() {
            failOnWarning(/.*/);
            [pixel, laptop, iphone].forEach((device) => device.got = []);
            pixel.reachable = true;
            pixel.canSend = true;
            iphone.reachable = false;
            iphone.canSend = false;
            fakeConnect.devices = [pixel, laptop, iphone];
            fakeConnect.watches = true;
            outbox = createTemporaryObject(outboxComponent, testRoot);
            fakeApp.outbox = outbox;
        }

        function hold(catcher) {
            verify(outbox.enter(catcher));
            tryCompare(outbox, "phase", "dragging", 1000);
        }

        function test_passingByOpensNothing() {
            outbox.enter(island);
            wait(100);
            outbox.leave(island);
            wait(400);
            compare(outbox.phase, "");
        }

        function test_droppedOnADevice() {
            hold(island);
            // The next one may report before the last one says that it is gone.
            outbox.enter(onPixel);
            outbox.leave(island);
            compare(outbox.aimedAt, "a");
            wait(600);
            compare(outbox.phase, "dragging");
            outbox.drop(onPixel, ["file:///a.txt", "file:///folder", "https://example.org"], "");
            compare([pixel.got, laptop.got], [["file:///a.txt", "https://example.org"], []]);
            compare([outbox.phase, outbox.content, outbox.log], ["", null, ["sent 2 items to Pixel"]]);
        }

        function test_leavingClosesIt() {
            hold(island);
            outbox.leave(island);
            compare(outbox.phase, "dragging");
            tryCompare(outbox, "phase", "", 1000);
            compare(outbox.log, []);
        }

        // The window under the pointer was replaced by another one, and nobody moves.
        function test_holdingStill() {
            hold(island);
            outbox.lose(island);
            wait(900);
            compare(outbox.phase, "dragging");
            outbox.enter(onPixel);
            outbox.drop(onPixel, [], "hello");
            compare(pixel.got, ["text: hello"]);
        }

        function test_besideThemItAsks() {
            hold(island);
            outbox.drop(island, ["file:///a.txt"], "");
            compare([outbox.phase, outbox.log], ["choosing", []]);
            // Nothing else is taken meanwhile.
            compare(outbox.enter(onPixel), false);
            outbox.choose("b");
            compare([laptop.got, outbox.phase], [["file:///a.txt"], ""]);
            outbox.choose("b");
            compare(laptop.got.length, 1);
        }

        function test_droppedBeforeItOpens() {
            outbox.enter(island);
            outbox.drop(island, ["file:///a.txt"], "");
            compare(outbox.phase, "choosing");
            wait(400);
            compare(outbox.phase, "choosing");
            outbox.putAway();
            compare([outbox.content, pixel.got, laptop.got, outbox.log], [null, [], [], []]);
        }

        function test_theOnlyDeviceNeedsNoQuestion() {
            fakeConnect.devices = [pixel];
            hold(island);
            compare(outbox.aimedAt, "a");
            outbox.drop(island, ["file:///a.txt"], "");
            compare(pixel.got, ["file:///a.txt"]);
        }

        function test_nothingUsable() {
            hold(island);
            outbox.drop(onPixel, ["file:///folder", "smb://server/a"], "");
            compare([outbox.log, outbox.phase, pixel.got], [["refused"], "", []]);
        }

        function test_whoIsOffered() {
            const names = () => outbox.candidates.map((device) => device.name);
            compare(names(), ["Pixel", "Laptop", "iPhone"]);
            pixel.canSend = false;
            compare(names(), ["Laptop", "iPhone"]);
            // Nobody would notice that it comes.
            fakeConnect.watches = false;
            compare(names(), ["Laptop"]);
            laptop.paired = false;
            compare(outbox.enter(island), false);
            laptop.paired = true;
            outbox.open = false;
            compare(outbox.enter(island), false);
            outbox.open = true;
        }

        function test_theyKeepTheirPlaces() {
            hold(island);
            fakeConnect.devices = [laptop, iphone];
            compare(outbox.targets.map((one) => one.name), ["Pixel", "Laptop", "iPhone"]);
        }

        function test_waitsForAPhone() {
            hold(island);
            outbox.enter(onPhone);
            outbox.drop(onPhone, ["file:///a.txt"], "");
            compare(outbox.log, ["waits for iPhone"]);
            compare(outbox.timeLeft(outbox.waiting[0]), 1);
            hold(island);
            outbox.drop(onPhone, ["file:///b.txt"], "");
            compare([outbox.waiting.length, outbox.wordsFor(outbox.waiting[0].content)], [1, "2 files"]);
            // It is there, and a moment later it says what it can do.
            iphone.reachable = true;
            wait(50);
            compare(iphone.got, []);
            iphone.canSend = true;
            tryCompare(outbox, "waiting", []);
            compare(iphone.got, ["file:///a.txt", "file:///b.txt"]);
            compare(outbox.log[2], "sent 2 files to iPhone");
        }

        function test_doesNotWaitForEver() {
            outbox.patience = 400;
            outbox.give("c", { "files": ["file:///a.txt"], "links": [], "text": "", "refused": 0 });
            tryCompare(outbox, "waiting", [], 2000);
            compare(outbox.log, ["waits for iPhone", "gave up on iPhone"]);
            iphone.reachable = true;
            iphone.canSend = true;
            wait(50);
            compare(iphone.got, []);
        }

        function test_calledOff() {
            outbox.give("c", { "files": ["file:///a.txt"], "links": [], "text": "", "refused": 0 });
            outbox.cancel("c");
            iphone.reachable = true;
            iphone.canSend = true;
            wait(50);
            compare([outbox.waiting, iphone.got], [[], []]);
        }

        function fields(view) {
            const found = [];
            const look = (item) => {
                if (item instanceof SendTarget)
                    found.push(item);

                Array.from(item.children).forEach(look);
            };
            look(view);
            return found;
        }

        function test_theView() {
            hold(island);
            const view = viewComponent.createObject(testRoot);
            waitForRendering(view);
            compare(view.heading, "Send to…");
            compare(fields(view).map((field) => field.target.name), ["Pixel", "Laptop", "iPhone"]);
            outbox.enter(onPixel);
            compare([view.heading, fields(view)[0].aimed, fields(view)[1].aimed], ["Send to Pixel", true, false]);
            outbox.enter(onPhone);
            compare(view.heading, "Send to iPhone once it is there");
            // Not while it is still held.
            mouseClick(fields(view)[1]);
            compare(laptop.got, []);
            outbox.drop(island, [], "hello");
            compare(view.heading, "Send text to…");
            mouseClick(fields(view)[1]);
            compare(laptop.got, ["text: hello"]);
            // While it fades out.
            compare([view.heading, fields(view).length], ["Send text to…", 3]);
            view.destroy();
            wait(0);
        }

        function test_theViewWithTheKeyboard() {
            outbox.enter(island);
            outbox.drop(island, [], "hello");
            const view = viewComponent.createObject(testRoot);
            waitForRendering(view);
            fields(view)[0].forceActiveFocus();
            keyClick(Qt.Key_Tab);
            verify(fields(view)[1].activeFocus);
            keyClick(Qt.Key_Return);
            compare(laptop.got, ["text: hello"]);
            view.destroy();
            wait(0);
        }
    }
}
