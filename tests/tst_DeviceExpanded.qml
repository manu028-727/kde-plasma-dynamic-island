import QtQuick
import QtTest
import "../contents/ui"
import "../contents/ui/activities"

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

    component FakeDevice: QtObject {
        property string deviceId: "a"
        property string name: "Pixel"
        property string type: "phone"
        property bool reachable: true
        property bool paired: true
        property int charge: 82
        property bool charging: true
        property bool canPing: true
        property bool canRing: true
        property bool canSend: true
        property bool canSendClipboard: true
        property bool hasFiles: true
        property var commands: []
        property var calls: []

        function note(what) {
            calls = calls.concat(what);
        }

        function ping() {
            note("ping");
        }

        function ring() {
            note("ring");
        }

        function sendClipboard() {
            note("clipboard");
        }

        function openFiles() {
            note("files");
        }

        function run(key) {
            note("run " + key);
        }
    }

    Component {
        id: deviceComponent

        FakeDevice {
        }
    }

    QtObject {
        id: fakeApp

        property string shownDevice: "a"
        property var said: []
        property var device: null
        property var chosen: []
        readonly property var kdeConnect: ({
                "canChoose": true,
                "deviceById": (id) => id === "a" ? fakeApp.device : null,
                "chargeOf": (one) => one.charge,
                "stateOf": (one) => one.reachable ? one.charge + "%" : "62% at 14:05",
                "chooseFiles": (id) => fakeApp.chosen = fakeApp.chosen.concat(id)
            })

        function say(parts) {
            said = said.concat(parts.join(" "));
        }
    }

    Component {
        id: pageComponent

        DeviceExpanded {
            app: fakeApp
            buttonHeight: 30
            width: 360
            height: 220
        }
    }

    TestCase {
        property var page: null
        property var device: null

        name: "DeviceExpanded"
        when: windowShown

        function init() {
            fakeApp.said = [];
            fakeApp.chosen = [];
            fakeApp.shownDevice = "a";
            device = createTemporaryObject(deviceComponent, testRoot);
            fakeApp.device = device;
            page = createTemporaryObject(pageComponent, testRoot);
            waitForRendering(page);
        }

        function all(type) {
            const found = [];
            const look = (item) => {
                if (!item.visible)
                    return ;

                if (item instanceof type)
                    found.push(item);

                Array.from(item.children).forEach(look);
            };
            look(page);
            return found;
        }

        function test_onlyWhatItSupports() {
            compare(all(IslandButton).map((button) => button.tooltipText), ["Send files", "Send the clipboard", "Ring device", "Open its files", "Ping device"]);
            // An iPhone.
            device.hasFiles = false;
            device.canRing = false;
            compare(all(IslandButton).map((button) => button.tooltipText), ["Send files", "Send the clipboard", "Ping device"]);
        }

        function test_buttons() {
            all(IslandButton).forEach((button) => mouseClick(button));
            compare([device.calls, fakeApp.chosen], [["clipboard", "ring", "files", "ping"], ["a"]]);
            compare(page.done, "A ping was sent");
            tryCompare(page, "done", "", 4000);
        }

        function test_commands() {
            device.commands = [{ "key": "k1", "name": "Suspend" }, { "key": "k2", "name": "Lights off" }];
            compare(all(TextButton).map((button) => button.text), ["Suspend", "Lights off"]);
            mouseClick(all(TextButton)[1]);
            compare([device.calls, page.done], [["run k2"], "Lights off was started"]);
        }

        // No button that can't do anything, and a word about it.
        function test_goesAwayAndComesBack() {
            device.reachable = false;
            compare([all(IslandButton).length, all(TextButton).length], [0, 0]);
            compare(fakeApp.said, ["Pixel Not in reach"]);
            device.reachable = true;
            compare(all(IslandButton).length, 5);
            compare(fakeApp.said[1], "Pixel 82%");
        }

        // While the view fades out.
        function test_keepsWhatItShowed() {
            fakeApp.shownDevice = "";
            compare(page.device, device);
        }
    }
}
