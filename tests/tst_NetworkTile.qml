import QtQuick
import QtTest
import "../contents/ui/controlcenter" as Tiles
import "../contents/ui/system/NetworkState.js" as NetworkState

Item {
    id: testRoot

    width: 500
    height: 400

    // Plasma normally provides this to every applet component.
    function i18n(text) {
        return text;
    }

    // Stands in for main.qml.
    QtObject {
        id: testApp

        property bool networkingEnabled: true
        property int settingsOpened: 0
        property int refreshes: 0
        readonly property QtObject layout: QtObject {
            property bool editing: false
        }
        readonly property QtObject network: QtObject {
            readonly property var overview: NetworkState.summarize(NetworkState.parseDevices("wifi:wlan0:connected:<b>A very long network name</b>"), NetworkState.parseAddresses("GENERAL.DEVICE:wlan0\nIP4.ADDRESS[1]:192.0.2.1/24"), NetworkState.parseWifi("*:Example:100:wlan0"), testApp.networkingEnabled, true, {
                "wifi": "Wi-Fi",
                "offline": "Offline",
                "networkingDisabled": "Networking disabled"
            })

            function refresh() {
                testApp.refreshes++;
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
            testApp.refreshes = 0;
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
            return find(tile, (item) => item.glyph === glyph && item !== tile);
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

        function test_connectionChange() {
            const tile = createTemporaryObject(tileComponent, testRoot);
            compare([tile.active, tile.title, tile.detail], [true, "<b>A very long network name</b>", "192.0.2.1"]);
            testApp.networkingEnabled = false;
            compare([tile.active, tile.title, tile.glyph], [false, "Offline", "wifi-off"]);
        }

        function test_clicksAndEditMode() {
            const tile = createTemporaryObject(tileComponent, testRoot);
            wait(30);
            mouseClick(tile, 30, tile.height - 20);
            compare(testApp.settingsOpened, 1);
            const refresh = button(tile, "refresh");
            const settings = button(tile, "settings");
            verify(refresh && settings);
            mouseClick(refresh);
            compare([testApp.refreshes, testApp.settingsOpened], [1, 1]);
            mouseClick(settings);
            compare(testApp.settingsOpened, 2);
            testApp.layout.editing = true;
            mouseClick(tile, 30, tile.height - 20);
            // The buttons were made anew, switched off.
            mouseClick(button(tile, "refresh"));
            compare([testApp.refreshes, testApp.settingsOpened], [1, 2]);
        }

        function test_keyboard() {
            const tile = createTemporaryObject(tileComponent, testRoot);
            tile.forceActiveFocus();
            keyClick(Qt.Key_Space);
            compare(testApp.settingsOpened, 1);
            compare(tile.Accessible.name, "<b>A very long network name</b>");
        }
    }
}
