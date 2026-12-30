import QtQuick
import QtTest
import "../contents/ui/controlcenter" as Tiles
import "../contents/ui/system/NetworkState.js" as NetworkState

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

            readonly property bool wifiEnabled: true
            readonly property bool wifiAvailable: true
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

        function test_clicksAndEditMode() {
            const tile = createTemporaryObject(tileComponent, testRoot);
            wait(30);
            mouseClick(row(tile, "<b>A very long network name</b>"));
            compare(testApp.settingsOpened, 1);
            mouseClick(button(tile, "wifi"));
            compare([testApp.wifiSwitched, testApp.settingsOpened], [1, 1]);
            mouseClick(button(tile, "settings"));
            compare(testApp.settingsOpened, 2);
            testApp.layout.editing = true;
            mouseClick(row(tile, "<b>A very long network name</b>"));
            mouseClick(button(tile, "wifi"));
            compare([testApp.wifiSwitched, testApp.settingsOpened], [1, 2]);
        }
    }
}
