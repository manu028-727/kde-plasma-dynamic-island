import QtQuick
import QtTest
import "../contents/ui/system"

// Finding and pairing Bluetooth devices, with a pretend service.
Item {
    id: testRoot

    function i18n(text, ...values) {
        return values.reduce((result, value, i) => result.replace("%" + (i + 1), value), text);
    }

    function i18nc(context, text, ...values) {
        return i18n(text, ...values);
    }

    // Like a call to the system: the answer comes when the test wants it.
    Component {
        id: callComponent

        QtObject {
            signal finished(var answer)
        }
    }

    component Device: QtObject {
        id: device

        required property string address
        required property string name
        property string icon: "audio-headset"
        property bool paired: false
        property bool connected: false
        property bool trusted: false
        property var calls: []
        property var call: null

        function begin(what) {
            calls = calls.concat(what);
            call = callComponent.createObject(testRoot);
            return call;
        }

        function pair() {
            return begin("pair");
        }

        function connectToDevice() {
            return begin("connect");
        }

        function disconnectFromDevice() {
            return begin("disconnect");
        }

        function cancelPairing() {
            calls = calls.concat("cancel");
            call.finished({ "error": 1 });
        }
    }

    Device {
        id: earbuds

        address: "01"
        name: "Earbuds"
    }

    Device {
        id: keyboard

        address: "02"
        name: "Keyboard"
        icon: "input-keyboard"
    }

    Device {
        id: phone

        address: "03"
        name: "Phone"
        icon: "phone"
    }

    QtObject {
        id: fakeService

        property var calls: []
        property bool looking: false
        property var devices: []
        readonly property string strangers: JSON.stringify(devices.filter((device) => !device.paired).map((device) => ({ "address": device.address, "name": device.name, "icon": device.icon, "near": true })))

        function find(address) {
            return devices.find((device) => device.address === address) ?? null;
        }

        function startSearch() {
            calls = calls.concat("start");
        }

        function stopSearch() {
            calls = calls.concat("stop");
        }

        function forget(device) {
            devices = devices.filter((one) => one !== device);
        }
    }

    Component {
        id: pairingComponent

        BluetoothPairing {
            service: fakeService
            powered: true
        }
    }

    SignalSpy {
        id: windows

        signalName: "windowWanted"
    }

    TestCase {
        property var pairing: null

        name: "BluetoothPairing"

        function initTestCase() {
            failOnWarning(/.*/);
        }

        function init() {
            for (const device of [earbuds, keyboard, phone]) {
                device.paired = false;
                device.connected = false;
                device.trusted = false;
                device.calls = [];
            }
            fakeService.devices = [];
            pairing = createTemporaryObject(pairingComponent, testRoot);
            windows.target = pairing;
            windows.clear();
            fakeService.calls = [];
            pairing.watchers = 1;
        }

        function names() {
            wait(0);
            return pairing.found.map((device) => device.name);
        }

        function test_nothingWithoutASearch() {
            fakeService.devices = [earbuds];
            compare(names(), []);
            compare([fakeService.looking, fakeService.calls.length], [false, 0]);
        }

        // In the order in which they come, so that nothing moves away from under the pointer.
        function test_searching() {
            pairing.search();
            verify(fakeService.looking);
            fakeService.devices = [phone];
            compare(names(), ["Phone"]);
            fakeService.devices = [earbuds, phone, keyboard];
            compare(names(), ["Phone", "Earbuds", "Keyboard"]);
            fakeService.devices = [earbuds, keyboard];
            compare(names(), ["Earbuds", "Keyboard"]);
            pairing.endSearch();
            // What was found is still there, but nothing new comes.
            fakeService.devices = [earbuds, keyboard, phone];
            compare(names(), ["Earbuds", "Keyboard"]);
            compare(fakeService.calls, ["start", "stop"]);
        }

        function test_onlyWhileSomebodyLooks() {
            pairing.search();
            fakeService.devices = [earbuds];
            compare(names(), ["Earbuds"]);
            pairing.watchers = 0;
            // The list may only go on somewhere else.
            wait(300);
            pairing.watchers = 1;
            wait(1500);
            verify(pairing.searching);
            pairing.watchers = 0;
            tryCompare(pairing, "searching", false, 2500);
            compare(names(), []);
            compare([fakeService.calls, fakeService.looking], [["start", "stop"], false]);
        }

        function test_notWhileItIsOff() {
            pairing.powered = false;
            pairing.search();
            compare([pairing.searching, fakeService.calls.length], [false, 0]);
        }

        function test_pairing() {
            pairing.search();
            fakeService.devices = [earbuds];
            wait(0);
            pairing.pair("01");
            compare(fakeService.calls, ["start", "stop"]);
            compare([pairing.busyAddress, pairing.stateOf(pairing.found[0])], ["01", "Pairing…"]);
            earbuds.paired = true;
            earbuds.call.finished({ "error": 0 });
            // As Plasma does it: it may connect by itself from now on.
            verify(earbuds.trusted);
            compare(earbuds.calls, ["pair", "connect"]);
            compare(pairing.stateOf({ "address": "01", "connected": false }), "Connecting…");
            earbuds.connected = true;
            earbuds.call.finished({ "error": 0 });
            compare([pairing.busyAddress, pairing.failedAddress, names().length], ["", "", 0]);
        }

        function test_failing() {
            fakeService.devices = [earbuds];
            pairing.search();
            wait(0);
            pairing.pair("01");
            earbuds.call.finished({ "error": 5 });
            compare([pairing.busyAddress, pairing.stateOf(pairing.found[0])], ["", "Could not pair"]);
            compare(earbuds.trusted, false);
        }

        // Another click while it is pairing. Whoever does that knows that it didn't work.
        function test_canceling() {
            fakeService.devices = [earbuds];
            pairing.search();
            wait(0);
            pairing.pair("01");
            pairing.pair("01");
            compare(earbuds.calls, ["pair", "cancel"]);
            compare([pairing.busyAddress, pairing.failedAddress], ["", ""]);
        }

        // There is a code to type on it, which only Plasma's own window shows.
        function test_keyboard() {
            fakeService.devices = [keyboard];
            pairing.pair("02");
            compare([windows.count, keyboard.calls.length, pairing.busyAddress], [1, 0, ""]);
        }

        // A phone is paired for sending files, there may be nothing to connect to.
        function test_phone() {
            fakeService.devices = [phone];
            pairing.pair("03");
            phone.paired = true;
            phone.call.finished({ "error": 0 });
            phone.call.finished({ "error": 5 });
            compare(pairing.failedAddress, "");
        }

        function test_connectingAndForgetting() {
            earbuds.paired = true;
            fakeService.devices = [earbuds];
            pairing.toggleDevice("01");
            compare(earbuds.calls, ["connect"]);
            earbuds.call.finished({ "error": 5 });
            compare(pairing.stateOf({ "address": "01", "connected": false }), "Could not connect");
            pairing.forget("01");
            compare(fakeService.devices.length, 0);
            pairing.toggleDevice("01");
            pairing.pair("01");
            compare(pairing.busyAddress, "");
        }

        function test_withoutBluetooth() {
            pairing.service = null;
            pairing.powered = false;
            pairing.search();
            pairing.pair("01");
            pairing.toggleDevice("01");
            pairing.forget("01");
            compare(names(), []);
        }
    }
}
