import QtQuick
import QtTest
import "../contents/ui/system"

// Connecting to a Wi-Fi network, with a pretend network management.
Item {
    id: testRoot

    function i18n(text, ...values) {
        return values.reduce((result, value, i) => result.replace("%" + (i + 1), value), text);
    }

    function i18nc(context, text, ...values) {
        return i18n(text, ...values);
    }

    QtObject {
        id: fakeHandler

        property var calls: []

        function note(...call) {
            calls = calls.concat([call]);
        }

        function activateConnection(...all) {
            note("activate", ...all);
        }

        function addAndActivateConnection(...all) {
            note("add", ...all);
        }

        function deactivateConnection(...all) {
            note("deactivate", ...all);
        }

        function removeConnection(...all) {
            note("remove", ...all);
        }
    }

    Component {
        id: joinComponent

        WifiJoin {
            handler: fakeHandler
        }
    }

    SignalSpy {
        id: windows

        signalName: "windowOpened"
    }

    SignalSpy {
        id: ends

        signalName: "settled"
    }

    TestCase {
        property var join: null

        name: "WifiJoin"

        function initTestCase() {
            failOnWarning(/.*/);
        }

        function init() {
            fakeHandler.calls = [];
            join = createTemporaryObject(joinComponent, testRoot);
            windows.target = join;
            ends.target = join;
            windows.clear();
            ends.clear();
        }

        function one(ssid, more) {
            return Object.assign({ "ssid": ssid, "signal": 70, "security": "wpa", "known": false, "state": "", "connectionPath": "", "devicePath": "wlan", "specificPath": "ap-" + ssid }, more);
        }

        function known(ssid, more) {
            return one(ssid, Object.assign({ "known": true, "connectionPath": "saved-" + ssid }, more));
        }

        // What the system says about it, one after the other.
        function goes(...states) {
            for (const network of states) {
                join.nearby = [network];
                wait(0);
            }
        }

        function test_newOneAsksForItsPassword() {
            join.choose(one("Cafe"));
            compare([join.asking, fakeHandler.calls.length], ["Cafe", 0]);
            join.typed = "secret";
            join.connect(one("Cafe"), "secret123");
            compare(fakeHandler.calls, [["add", "wlan", "ap-Cafe", "secret123"]]);
            // It isn't kept.
            compare([join.asking, join.typed, join.busy, join.stateOf(one("Cafe"))], ["", "", "Cafe", "Connecting…"]);
            goes(one("Cafe"), known("Cafe", { "state": "connecting" }), known("Cafe", { "state": "connected" }));
            compare([join.busy, join.failed, ends.count], ["", "", 1]);
        }

        function test_anotherClickClosesTheField() {
            join.choose(one("Cafe"));
            join.typed = "secret";
            join.choose(one("Cafe"));
            compare([join.asking, join.typed], ["", ""]);
        }

        // The system keeps a network with a wrong password. The next click asks for another one.
        function test_wrongPassword() {
            join.connect(one("Cafe"), "wrong");
            goes(known("Cafe", { "state": "connecting" }), known("Cafe"));
            compare([join.busy, join.failed, join.stateOf(known("Cafe"))], ["", "Cafe", "Could not connect"]);
            fakeHandler.calls = [];
            join.choose(known("Cafe"));
            compare([join.asking, fakeHandler.calls.length], ["Cafe", 0]);
            join.connect(known("Cafe"), "right");
            compare(fakeHandler.calls, [["remove", "saved-Cafe"], ["add", "wlan", "ap-Cafe", "right"]]);
        }

        function test_knownAndOpenOnes() {
            join.choose(known("Home"));
            compare(fakeHandler.calls, [["activate", "saved-Home", "wlan", "ap-Home"]]);
            // One at a time.
            join.choose(one("Library", { "security": "none" }));
            compare(fakeHandler.calls.length, 1);
            goes(known("Home", { "state": "connecting" }), known("Home"));
            compare(join.failed, "Home");
            // Its password was right once, so it is only tried again.
            join.choose(known("Home"));
            compare([join.asking, fakeHandler.calls.length], ["", 2]);
            goes(known("Home", { "state": "connecting" }), known("Home", { "state": "connected" }));
            join.choose(one("Library", { "security": "none" }));
            compare(fakeHandler.calls[2], ["add", "wlan", "ap-Library"]);
        }

        // Plasma's window has the fields for that.
        function test_userName() {
            join.choose(one("University", { "security": "other" }));
            compare(fakeHandler.calls, [["add", "wlan", "ap-University"]]);
            compare([windows.count, join.busy, join.asking], [1, "", ""]);
        }

        function test_disconnecting() {
            const home = known("Home", { "state": "connected" });
            goes(home);
            join.choose(home);
            wait(0);
            compare(fakeHandler.calls, [["deactivate", "saved-Home", "wlan"]]);
            compare([join.busy, join.stateOf(home), ends.count], ["Home", "Disconnecting…", 0]);
            goes(known("Home", { "state": "disconnecting" }), known("Home"));
            compare([join.busy, join.failed, ends.count], ["", "", 1]);
        }

        function test_words() {
            compare(join.stateOf(one("a")), "With a password");
            compare(join.stateOf(one("a", { "security": "none" })), "Without a password");
            compare(join.stateOf(one("a", { "security": "other" })), "With a user name");
            compare(join.stateOf(known("a")), "Known");
            compare(join.stateOf(known("a", { "state": "connected" })), "Connected, 70%");
        }

        // Without Plasma's network management there is nothing to click, but nothing breaks either.
        function test_withoutHandler() {
            join.handler = null;
            join.connect(one("Cafe"), "secret123");
            join.forget(known("Cafe"));
            compare(join.busy, "");
        }
    }
}
