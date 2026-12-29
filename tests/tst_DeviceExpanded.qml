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

    // As system/Media.qml, with nothing playing.
    component FakeMedia: QtObject {
        property bool active: false
        property bool playing: true
        property string title: "Midnight Ferry"
        property string subtitle: "Paper Lanterns"
        property string artwork: ""
        property string picture: ""
        property string pictureBefore: ""
        property real pictureBlend: 1
        property color accent: "blue"
        property bool canGoPrevious: true
        property bool canGoNext: false
        property bool canPlayPause: true
        property bool canShuffle: true
        property bool canRepeat: true
        property bool shuffled: false
        property bool repeatsAll: false
        property bool repeatsOne: false
        property var other: null
        property string otherName: "VLC"
        property var calls: []

        function previous() {
            calls = calls.concat("previous");
        }

        function playPause() {
            calls = calls.concat("playPause");
        }

        function next() {
            calls = calls.concat("next");
        }

        function switchPlayer() {
            calls = calls.concat("switch");
        }
    }

    Component {
        id: mediaComponent

        FakeMedia {
        }
    }

    Component {
        id: pageComponent

        DeviceExpanded {
            app: fakeApp
            buttonHeight: 30
            width: 360
            height: 280
        }
    }

    TestCase {
        property var page: null
        property var device: null
        property var media: null

        name: "DeviceExpanded"
        when: windowShown

        function init() {
            fakeApp.said = [];
            fakeApp.chosen = [];
            fakeApp.shownDevice = "a";
            device = createTemporaryObject(deviceComponent, testRoot);
            fakeApp.device = device;
            media = createTemporaryObject(mediaComponent, testRoot);
            page = pageComponent.createObject(testRoot, { "media": media });
            waitForRendering(page);
        }

        // Before what it shows.
        function cleanup() {
            page.destroy();
            wait(0);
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
            wait(0);
            device.reachable = false;
            // While they fade, a click does nothing.
            all(IslandButton).forEach((button) => mouseClick(button));
            compare(device.calls, []);
            tryVerify(() => all(IslandButton).length === 0 && all(TextButton).length === 0);
            compare(fakeApp.said, ["Pixel Not in reach"]);
            device.reachable = true;
            tryVerify(() => all(IslandButton).length === 5);
            compare(fakeApp.said[1], "Pixel 82%");
        }

        // Below its own buttons, which stay where they are.
        function test_whatPlaysOnIt() {
            compare(all(DevicePlayer).length, 0);
            wait(0);
            const before = all(IslandButton).map((button) => button.mapToItem(page, 0, 0).y);
            media.active = true;
            tryVerify(() => all(DevicePlayer)[0]?.opacity === 1);
            const names = all(IslandButton).map((button) => button.tooltipText);
            compare(names.slice(5), ["Previous", "Pause", "Next"]);
            compare(all(IslandButton).slice(0, 5).map((button) => button.mapToItem(page, 0, 0).y), before);
            const card = all(DevicePlayer)[0];
            verify(card.y >= before[0] + 40 && card.y + card.height <= page.height);
            all(IslandButton).slice(5).forEach((button) => mouseClick(button));
            compare(media.calls, ["previous", "playPause"], "next is switched off");
            media.playing = false;
            compare(all(IslandButton)[6].tooltipText, "Play");
            media.active = false;
            // It fades.
            compare(all(DevicePlayer).length, 1);
            tryVerify(() => all(DevicePlayer).length === 0);
        }

        function test_anotherPlayer() {
            media.active = true;
            tryVerify(() => all(DevicePlayer)[0]?.opacity === 1);
            media.other = media;
            const button = all(IslandButton).find((one) => one.tooltipText === "Show VLC");
            verify(button);
            mouseClick(button);
            compare(media.calls, ["switch"]);
        }

        function test_playerGoesWithTheDevice() {
            media.active = true;
            tryVerify(() => all(DevicePlayer)[0]?.opacity === 1);
            device.reachable = false;
            tryVerify(() => all(DevicePlayer).length === 0 && all(IslandButton).length === 0);
        }

        // While the view fades out.
        function test_playerStaysWhileItCloses() {
            media.active = true;
            tryVerify(() => all(DevicePlayer)[0]?.opacity === 1);
            fakeApp.shownDevice = "";
            media.active = false;
            wait(300);
            compare([all(DevicePlayer).length, all(IslandButton).length], [1, 8]);
        }

        // While the view fades out.
        function test_keepsWhatItShowed() {
            fakeApp.shownDevice = "";
            compare(page.device, device);
        }
    }
}
