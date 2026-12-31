import QtQuick
import QtTest
import "../contents/ui/controlcenter" as Tiles
import "../contents/ui/system"
import "../contents/ui/system/NetworkState.js" as NetworkState
import "../contents/ui/theme"

Item {
    id: testRoot

    width: 500
    height: 400

    // Plasma normally provides these to every applet component.
    function i18n(text, ...values) {
        return values.reduce((result, value, i) => result.replace("%" + (i + 1), value), text);
    }

    function i18nc(context, text, ...values) {
        return i18n(text, ...values);
    }

    // Stands in for main.qml.
    QtObject {
        id: testApp

        property bool networkingEnabled: true
        property int settingsOpened: 0
        property var listsOpened: []

        function showList(id) {
            listsOpened = listsOpened.concat(id);
        }

        property int wifiSwitched: 0
        property var vpns: []
        property var vpnsClicked: []
        readonly property QtObject layout: QtObject {
            property bool editing: false
        }
        readonly property QtObject network: QtObject {
            readonly property var overview: NetworkState.summarize(NetworkState.parseDevices("wifi:wlan0:connected:<b>A very long network name</b>"), NetworkState.parseAddresses("GENERAL.DEVICE:wlan0\nIP4.ADDRESS[1]:192.0.2.1/24"), NetworkState.parseWifi("*:Example:100:wlan0"), testApp.networkingEnabled, true, {
                "wifi": "Wi-Fi",
                "offline": "Offline",
                "networkingDisabled": "Networking disabled",
                "percent": (value) => value + "%"
            })

            property bool wifiEnabled: true
            property bool wifiAvailable: true
            property int watchers: 0
            property var nearby: []
            property bool searching: false
            readonly property WifiJoin wifi: WifiJoin {
                nearby: testApp.network.nearby
                handler: testApp.handler
            }
            readonly property var vpns: testApp.vpns
            readonly property string busyVpn: ""

            function toggleWifi() {
                testApp.wifiSwitched++;
            }

            function toggleVpn(vpn) {
                testApp.vpnsClicked = testApp.vpnsClicked.concat(vpn.uuid);
            }

            function stateOfVpn(vpn) {
                return vpn.active ? "Connected" : "Not connected";
            }
        }
        readonly property QtObject handler: QtObject {
            property var calls: []

            function addAndActivateConnection(...all) {
                calls = calls.concat([all]);
            }

            function removeConnection(path) {
                calls = calls.concat([["remove", path]]);
            }
        }
        readonly property QtObject island: QtObject {
            property bool menuOpen: false
            property int keyboardTaken: 0

            function takeKeyboard() {
                keyboardTaken++;
            }

            function goBack() {
            }
        }
        property int listRows: 0
        readonly property QtObject session: QtObject {
            function openSettings(page) {
                if (page === "network")
                    testApp.settingsOpened++;

            }
        }
    }

    Component {
        id: tileComponent

        Tiles.NetworkTile {
            width: 200
            height: 148
            app: testApp
        }
    }

    TestCase {
        name: "NetworkTile"
        when: windowShown

        function initTestCase() {
            failOnWarning(/.*/);
        }

        function init() {
            testApp.layout.editing = false;
            testApp.networkingEnabled = true;
            testApp.settingsOpened = 0;
            testApp.wifiSwitched = 0;
            testApp.vpnsClicked = [];
            testApp.network.nearby = [];
            testApp.network.wifi.reset();
            testApp.network.wifi.busy = "";
            testApp.handler.calls = [];
            testApp.vpns = [{
                "name": "Office",
                "uuid": "one",
                "active": false
            }, {
                "name": "Home",
                "uuid": "two",
                "active": true
            }];
        }

        function find(item, matches) {
            if (matches(item))
                return item;
            for (let i = 0; i < item.children.length; ++i) {
                const found = find(item.children[i], matches);
                if (found)
                    return found;
            }
            return null;
        }

        function button(tile, glyph) {
            return find(tile, (item) => item !== tile && item.glyph === glyph && item.tooltipText !== undefined);
        }

        function verifyBounds(item, tile) {
            if (!item.visible)
                return ;

            const p = item.mapToItem(tile, 0, 0);
            verify(p.x >= -1 && p.y >= -1 && p.x + item.width <= tile.width + 1 && p.y + item.height <= tile.height + 1, `${item} exceeds ${tile.width}x${tile.height}: ${p.x},${p.y} ${item.width}x${item.height}`);
            if (item.text === "<b>A very long network name</b>")
                compare(item.textFormat, Text.PlainText);

            // Check what is laid out, leaving each control's internal styling to Qt.
            if (item.spacing !== undefined) {
                for (let i = 0; i < item.children.length; ++i)
                    verifyBounds(item.children[i], tile);
            }
        }

        // Every size a tile can have, in cells of 44 pixels.
        function test_sizes_data() {
            const rows = [];
            for (let w = 1; w <= 8; ++w) {
                for (let h = 1; h <= 6; ++h)
                    rows.push({ "tag": `${w}x${h}`, "w": w * 52 - 8, "h": h * 52 - 8 });
            }
            return rows;
        }

        function test_sizes(data) {
            const tile = createTemporaryObject(tileComponent, testRoot, { "width": data.w, "height": data.h });
            wait(0);
            for (let i = 0; i < tile.children.length; ++i)
                verifyBounds(tile.children[i], tile);
        }

        function row(tile, title) {
            return find(tile, (item) => item !== tile && item.chosen !== undefined && item.title === title);
        }

        function test_connectionChange() {
            const tile = createTemporaryObject(tileComponent, testRoot);
            compare([tile.active, tile.title, tile.status, tile.count], [true, "Network", "<b>A very long network name</b>", 3]);
            compare(row(tile, "<b>A very long network name</b>").detail, "Wi-Fi 100%  192.0.2.1");
            testApp.networkingEnabled = false;
            compare([tile.active, tile.status, tile.glyph, tile.count], [false, "Offline", "wifi-off", 2]);
        }

        // Without room for rows, it says what is connected.
        function test_small() {
            const tile = createTemporaryObject(tileComponent, testRoot, { "width": 96, "height": 96 });
            compare([tile.title, tile.status], ["<b>A very long network name</b>", "Wi-Fi 100%"]);
            wait(30);
            tile.moduleId = "wifiDevices";
            testApp.listsOpened = [];
            mouseClick(tile);
            const button = find(tile, (item) => item !== tile && item.symbolOnly !== undefined);
            button.forceActiveFocus();
            keyClick(Qt.Key_Space);
            // The whole list, in a view of its own.
            compare(testApp.listsOpened, ["wifiDevices", "wifiDevices"]);
            compare(button.Accessible.name, "<b>A very long network name</b>");
        }

        function test_vpns() {
            const tile = createTemporaryObject(tileComponent, testRoot, { "height": 200 });
            wait(30);
            verify(!row(tile, "Office").chosen);
            verify(row(tile, "Home").chosen);
            mouseClick(row(tile, "Office"));
            const home = row(tile, "Home");
            home.forceActiveFocus();
            keyClick(Qt.Key_Space);
            compare(testApp.vpnsClicked, ["one", "two"]);
            // The row stays when something in it changes, and the keyboard with it.
            testApp.vpns = [testApp.vpns[0], Object.assign({}, testApp.vpns[1], { "active": false })];
            verify(home.activeFocus);
            verify(!home.chosen);
        }

        function test_clicks() {
            const tile = createTemporaryObject(tileComponent, testRoot);
            wait(30);
            mouseClick(row(tile, "<b>A very long network name</b>"));
            compare(testApp.settingsOpened, 1);
            // The symbol is the switch.
            mouseClick(find(tile, (item) => item.action !== undefined && item.action?.text === "Switch Wi-Fi off"));
            compare([testApp.wifiSwitched, testApp.settingsOpened], [1, 1]);
            mouseClick(button(tile, "settings"));
            compare(testApp.settingsOpened, 2);
        }

        function around(count) {
            return NetworkState.nearbyFrom([{ "name": "Example", "ssid": "Example", "signal": 100, "security": "wpa", "state": "connected", "connectionPath": "c1", "devicePath": "wlan", "specificPath": "ap0", "uuid": "u1" }].concat(Array.from({ "length": count }, (none, i) => ({ "name": "Net " + i, "ssid": "Net " + i, "signal": 50, "security": i === 0 ? "none" : "wpa", "state": "", "connectionPath": "", "devicePath": "wlan", "specificPath": "ap" + (i + 1), "uuid": "" }))));
        }

        // It searches for as long as there is a list to see.
        function test_watching() {
            compare(testApp.network.watchers, 0);
            const small = createTemporaryObject(tileComponent, testRoot, { "width": 96, "height": 96 });
            compare(testApp.network.watchers, 0);
            const tile = createTemporaryObject(tileComponent, testRoot);
            compare(testApp.network.watchers, 1);
            tile.visible = false;
            compare(testApp.network.watchers, 0);
            tile.visible = true;
            tile.destroy();
            wait(0);
            compare(testApp.network.watchers, 0);
        }

        function test_nearby() {
            testApp.network.nearby = around(3);
            const tile = createTemporaryObject(tileComponent, testRoot, { "width": 380, "height": 380, "opened": true });
            wait(30);
            // The one in use is not there twice.
            compare(tile.entries.map((entry) => entry.title), ["Example", "Net 0", "Net 1", "Net 2", "Office", "Home"]);
            compare(tile.count, 6);
            compare([row(tile, "Example").chosen, row(tile, "Example").mark], [true, "lock"]);
            compare([row(tile, "Net 0").chosen, row(tile, "Net 0").mark, row(tile, "Net 0").detail], [false, "", "Without a password"]);
            mouseClick(row(tile, "Net 0"));
            compare(testApp.handler.calls, [["wlan", "ap1"]]);
            verify(row(tile, "Net 0").waiting);
        }

        function test_password() {
            testApp.network.nearby = around(3);
            const tile = createTemporaryObject(tileComponent, testRoot, { "width": 380, "height": 380, "opened": true });
            wait(30);
            testApp.island.keyboardTaken = 0;
            mouseClick(row(tile, "Net 1"));
            const field = () => find(tile, (item) => item instanceof TextInput && item.visible);
            verify(field()?.activeFocus);
            compare(testApp.island.keyboardTaken, 1);
            compare(field().echoMode, TextInput.Password);
            for (const letter of "short")
                keyClick(letter);
            keyClick(Qt.Key_Return);
            compare(testApp.handler.calls.length, 0, "too short for any network");
            // The rows change, and what was typed stays.
            testApp.network.nearby = around(5);
            wait(30);
            compare(field().text, "short");
            for (const letter of "er1")
                keyClick(letter);
            mouseClick(button(tile, "eye"));
            compare(field().echoMode, TextInput.Normal);
            keyClick(Qt.Key_Return);
            compare(testApp.handler.calls, [["wlan", "ap2", "shorter1"]]);
            compare(field(), null);
            compare(testApp.network.wifi.typed, "");
        }

        // Escape only closes the field, and the keyboard is where it was.
        function test_passwordEscape() {
            testApp.network.nearby = around(3);
            const tile = createTemporaryObject(tileComponent, testRoot, { "width": 380, "height": 380, "opened": true });
            wait(30);
            row(tile, "Net 1").forceActiveFocus();
            keyClick(Qt.Key_Space);
            compare(testApp.network.wifi.asking, "Net 1");
            keyClick(Qt.Key_Escape);
            compare(testApp.network.wifi.asking, "");
            verify(row(tile, "Net 1").activeFocus);
        }

        function test_menu() {
            testApp.network.nearby = around(1);
            const tile = createTemporaryObject(tileComponent, testRoot, { "width": 380, "height": 380, "opened": true });
            const texts = (name) => tile.menuOf(tile.entries.find((entry) => entry.title === name)).map((entry) => entry.text);
            compare(texts("Example"), ["Disconnect", "Forget this network"]);
            compare(texts("Net 0"), ["Connect"]);
            compare(texts("Office"), []);
            tile.menuOf(tile.entries[0])[1].run();
            compare(testApp.handler.calls, [["remove", "c1"]]);
        }
    }
}
