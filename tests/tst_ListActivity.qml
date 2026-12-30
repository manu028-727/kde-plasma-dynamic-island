import QtQuick
import QtTest
import "../contents/ui/activities"
import "../contents/ui/controlcenter"
import "../contents/ui/theme"

// The lists of the control center in a view of their own.
Item {
    id: testRoot

    width: 500
    height: 700

    // Plasma normally provides these to every applet component.
    function i18n(text, ...values) {
        return values.reduce((result, value, i) => result.replace("%" + (i + 1), value), text);
    }

    function i18nc(context, text, ...values) {
        return i18n(text, ...values);
    }

    function i18np(one, many, count) {
        return (count === 1 ? one : many).replace("%1", count);
    }

    // Stands in for main.qml.
    QtObject {
        id: fakeApp

        property string shownList: ""
        property int listRows: 0
        property int back: 0
        readonly property QtObject island: QtObject {
            function goBack() {
                fakeApp.back++;
            }
        }
        readonly property var layout: ({ "editing": false, "names": { "bluetoothDiscovery": "Bluetooth Devices", "soundOutput": "Sound Output" } })
        readonly property QtObject bluetooth: QtObject {
            property bool powered: true
            property bool available: true
            property string summary: "On"
            property string busyAddress: ""
            property var devices: []
            property var paired: []

            function stateOf(device) {
                return "Connected";
            }
        }
        readonly property QtObject audio: QtObject {
            property var outputs: []
            readonly property var output: null

            function nameOf(device) {
                return device?.name ?? "";
            }

            function glyphOf(device) {
                return "speaker";
            }
        }
    }

    ListActivity {
        id: provider

        app: fakeApp
    }

    Component {
        id: viewComponent

        Loader {
            width: provider.expandedSize.width
            height: provider.expandedSize.height
            sourceComponent: provider.expandedComponent
        }
    }

    TestCase {
        name: "ListActivity"
        when: windowShown

        function initTestCase() {
            failOnWarning(/TypeError|ReferenceError|Binding loop/);
        }

        function devices(count) {
            return Array.from({ "length": count }, (none, i) => ({ "address": "a" + i, "name": "Device " + i, "connected": true, "battery": -1, "glyph": "mouse" }));
        }

        function open(id) {
            fakeApp.listRows = provider.countOf(id);
            fakeApp.shownList = id;
            const view = createTemporaryObject(viewComponent, testRoot);
            verify(view);
            wait(50);
            return view;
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

        function cleanup() {
            fakeApp.shownList = "";
        }

        // As high as its rows need, so there is no "+1 more", and no room for another one either.
        function test_height_data() {
            return [1, 2, 3, 5, 8].map((count) => ({ "tag": count + " rows", "count": count }));
        }

        function test_height(data) {
            fakeApp.bluetooth.paired = devices(data.count);
            const list = find(open("bluetoothDiscovery"), (item) => item instanceof ListTile);
            verify(list && list.full && list.opened);
            compare([list.count, list.remaining <= 0, list.fitting], [data.count, true, data.count]);
        }

        // With more than that, there is a way to the others.
        function test_manyRows() {
            fakeApp.bluetooth.paired = devices(20);
            const list = find(open("bluetoothDiscovery"), (item) => item instanceof ListTile);
            compare(list.capacity, provider.most);
            verify(list.remaining > 0);
        }

        // One comes or goes while it is open.
        function test_followsTheList() {
            fakeApp.bluetooth.paired = devices(2);
            const view = open("bluetoothDiscovery");
            const before = provider.expandedSize.height;
            fakeApp.bluetooth.paired = devices(3);
            compare(fakeApp.listRows, 3);
            compare(provider.expandedSize.height, before + Theme.rowHeight + Theme.px(4));
        }

        function test_empty() {
            fakeApp.audio.outputs = [];
            const list = find(open("soundOutput"), (item) => item instanceof ListTile);
            verify(list.full && list.count === 0);
            compare(provider.title, "Sound Output");
        }

        // The view fades out with what was in it.
        function test_keepsItsContent() {
            fakeApp.bluetooth.paired = devices(2);
            const view = open("bluetoothDiscovery");
            fakeApp.shownList = "";
            verify(!provider.active);
            const list = find(view, (item) => item instanceof ListTile);
            verify(list && list.count === 2);
        }

        function test_back() {
            fakeApp.bluetooth.paired = devices(2);
            const view = open("bluetoothDiscovery");
            mouseClick(find(view, (item) => item.glyph === "back" && item.tooltipText !== undefined));
            compare(fakeApp.back, 1);
        }
    }
}
