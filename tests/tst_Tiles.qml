import QtQuick
import QtTest
import "../contents/ui"
import "../contents/ui/controlcenter"
import "../contents/ui/system"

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

    function i18np(one, many, count) {
        return (count === 1 ? one : many).replace("%1", count);
    }

    // Stands in for main.qml.
    QtObject {
        id: fakeApp

        property double scrolledAt: 0
        property var done: []
        readonly property QtObject layout: QtObject {
            property bool editing: false

            function beginEdit() {
                fakeApp.done = fakeApp.done.concat("edit");
            }
        }
        readonly property QtObject island: QtObject {
            property bool menuOpen: false
        }
        readonly property QtObject session: QtObject {
            property string userName: "Samantha"
            property string hostName: "computer"
            property string runningText: "On for 2 d 3 h"
            property string runningTextShort: "On for 2 d"
            property url face
            property var can: everything
            readonly property var everything: ({
                "lock": true,
                "switchUser": true,
                "logout": true,
                "sleep": true,
                "hibernate": true,
                "restart": true,
                "shutdown": true
            })

            function leave(how) {
                fakeApp.done = fakeApp.done.concat(how);
            }

            function openSettings(page) {
                fakeApp.done = fakeApp.done.concat("settings " + page);
            }
        }
    }

    Component {
        id: userTile

        UserPowerTile {
            app: fakeApp
        }
    }

    Component {
        id: buttonTile

        ButtonTile {
            app: fakeApp
            glyph: "gauge"
            title: "Balanced"
            subtitle: "Power mode"
            detail: "Click to change"
            actions: [{
                "glyph": "settings",
                "text": "Power settings",
                "run": () => fakeApp.done = fakeApp.done.concat("action")
            }]
            onTriggered: fakeApp.done = fakeApp.done.concat("tile")
        }
    }

    Component {
        id: sliderTile

        SliderTile {
            app: fakeApp
            glyph: "speaker"
            title: "Volume"
            valueText: value + "%"
            value: 60
            maximum: 150
            mark: 100
            symbolAction: ({
                "text": "Mute",
                "run": () => fakeApp.done = fakeApp.done.concat("mute")
            })
            onMoved: (wanted) => value = wanted
        }
    }

    Component {
        id: sessionComponent

        Session {
            commands: Commands {
                function run(command, callback) {
                    fakeApp.done = fakeApp.done.concat(command);
                    if (callback)
                        callback("7500.12 100.00");

                }
            }
            clock: Clock {
            }
        }
    }

    TestCase {
        name: "Tiles"
        when: windowShown

        function initTestCase() {
            failOnWarning(/TypeError|ReferenceError|Binding loop/);
        }

        function init() {
            fakeApp.layout.editing = false;
            fakeApp.scrolledAt = 0;
            fakeApp.session.can = fakeApp.session.everything;
            fakeApp.done = [];
        }

        function all(item, matches, found = []) {
            for (let i = 0; i < item.children.length; ++i) {
                const child = item.children[i];
                if (!child.visible)
                    continue;

                if (matches(child))
                    found.push(child);

                all(child, matches, found);
            }
            return found;
        }

        function frameOf(item, tile) {
            const at = item.mapToItem(tile, 0, 0);
            return Qt.rect(at.x, at.y, item.width, item.height);
        }

        function apart(one, other) {
            return one.x + one.width <= other.x + 0.5 || other.x + other.width <= one.x + 0.5 || one.y + one.height <= other.y + 0.5 || other.y + other.height <= one.y + 0.5;
        }

        // Every size a tile can have, in cells of 44 pixels.
        function sizes() {
            const rows = [];
            for (let w = 1; w <= 8; ++w) {
                for (let h = 1; h <= 6; ++h)
                    rows.push({ "tag": `${w}x${h}`, "w": w * 52 - 8, "h": h * 52 - 8 });
            }
            return rows;
        }

        // Nothing sticks out, and nothing lies on something else.
        function verifyPlaces(tile, parts) {
            for (const part of parts) {
                const frame = frameOf(part, tile);
                verify(frame.x >= 0 && frame.y >= 0 && frame.x + frame.width <= tile.width + 0.5 && frame.y + frame.height <= tile.height + 0.5, `${part} sticks out: ${frame} in ${tile.width}x${tile.height}`);
            }
            for (let i = 0; i < parts.length; ++i) {
                for (let j = i + 1; j < parts.length; ++j)
                    verify(apart(frameOf(parts[i], tile), frameOf(parts[j], tile)), `${parts[i]} ${frameOf(parts[i], tile)} and ${parts[j]} ${frameOf(parts[j], tile)} overlap in ${tile.width}x${tile.height}`);
            }
        }

        function partsOf(tile) {
            return all(tile, (item) => item instanceof IslandButton || item instanceof Artwork || item.choice !== undefined || item instanceof PlasmaLabel && item.text.length > 0 && item.width > 0 && item.parent.parent?.choice === undefined);
        }

        function test_userSizes_data() {
            return sizes();
        }

        function test_userSizes(data) {
            const tile = createTemporaryObject(userTile, testRoot, { "width": data.w, "height": data.h });
            waitForPolish(testRoot.Window.window, 500);
            verifyPlaces(tile, partsOf(tile));
            // There is always a way to leave.
            if (data.h >= 96 || data.w >= 96)
                verify(all(tile, (item) => item.glyph === "power" && item.enabled).length > 0);

        }

        function test_buttonSizes_data() {
            return sizes();
        }

        function test_buttonSizes(data) {
            const choices = ["Saver", "Balanced", "Performance"].map((text) => ({
                "glyph": "gauge",
                "text": text,
                "checked": text === "Balanced",
                "run": () => fakeApp.done = fakeApp.done.concat(text)
            }));
            for (const some of [[], choices]) {
                const tile = createTemporaryObject(buttonTile, testRoot, { "width": data.w, "height": data.h, "choices": some });
                waitForPolish(testRoot.Window.window, 500);
                verifyPlaces(tile, partsOf(tile));
                compare(all(tile, (item) => item.choice !== undefined).length, some.length > 0 && data.w >= 140 && data.h >= 90 ? 3 : 0);
                // A wide tile says what it is, however low.
                if (data.w >= 140)
                    verify(all(tile, (item) => item.text === "Balanced" && item instanceof PlasmaLabel).length > 0);

            }
        }

        function test_choosing() {
            const names = [];
            const tile = createTemporaryObject(buttonTile, testRoot, { "width": 200, "height": 96, "choices": [{
                "glyph": "leaf",
                "text": "Saver",
                "run": () => names.push("saver")
            }, {
                "glyph": "gauge",
                "text": "Balanced",
                "run": () => names.push("balanced")
            }] });
            wait(30);
            const cells = all(tile, (item) => item.choice !== undefined);
            mouseClick(cells[1]);
            cells[0].forceActiveFocus();
            keyClick(Qt.Key_Return);
            compare(names, ["balanced", "saver"]);
            compare(fakeApp.done, []);
            mouseClick(tile, 100, 20);
            compare(fakeApp.done, ["tile"]);
            fakeApp.layout.editing = true;
            mouseClick(cells[1]);
            compare(names.length, 2);
        }

        function test_onlyWhatTheComputerCanDo() {
            fakeApp.session.can = Object.assign({}, fakeApp.session.everything, { "sleep": false, "hibernate": false });
            const tile = createTemporaryObject(userTile, testRoot, { "width": 408, "height": 148 });
            wait(30);
            const cells = all(tile, (item) => item.choice !== undefined);
            compare(cells.map((cell) => cell.text), ["Lock", "Log out", "Restart", "Shut down"]);
            cells.forEach((cell) => mouseClick(cell));
            compare(fakeApp.done, ["lock", "logout", "restart", "shutdown"]);
        }

        // As many buttons as the name leaves room for.
        function test_aLongName() {
            const tile = createTemporaryObject(userTile, testRoot, { "width": 304, "height": 96 });
            const short = tile.shortcuts.length;
            verify(short >= 1);
            fakeApp.session.userName = "Samantha Featherstonehaugh-Cholmondeley";
            compare(tile.shortcuts.length, 0);
            fakeApp.session.userName = "Samantha";
            compare(tile.shortcuts.length, short);
        }

        // How long the computer has been on is said shorter instead of being cut off.
        function test_littleRoom() {
            const tile = createTemporaryObject(userTile, testRoot, { "width": 408, "height": 96 });
            const label = (text) => all(tile, (item) => item instanceof PlasmaLabel && item.text === text).length;
            compare([label("On for 2 d 3 h"), label("On for 2 d")], [1, 0]);
            fakeApp.session.runningText = "On for a very long time that nobody would have thought possible";
            compare(label("On for 2 d"), 1);
            fakeApp.session.runningText = "On for 2 d 3 h";
        }

        function test_sliderSymbol() {
            const tile = createTemporaryObject(sliderTile, testRoot, { "width": 44, "height": 200 });
            wait(30);
            // A click on the symbol, then one that turns into sliding.
            mouseClick(tile, 22, 180);
            compare([fakeApp.done, tile.value], [["mute"], 60]);
            mousePress(tile, 22, 180);
            mouseMove(tile, 22, 100);
            verify(tile.value > 60);
            mouseRelease(tile, 22, 100);
            compare(fakeApp.done, ["mute"]);
            mouseClick(tile, 22, 10);
            compare(tile.value, 150);
        }

        function test_sliderWheel() {
            const tile = createTemporaryObject(sliderTile, testRoot, { "width": 44, "height": 200 });
            wait(30);
            mouseWheel(tile, 22, 60, 0, 120);
            compare(tile.value, 65);
            // To the side it does nothing.
            mouseWheel(tile, 22, 60, 120, 0);
            compare(tile.value, 65);
            // The page has just been scrolled, and goes on with it.
            fakeApp.scrolledAt = Date.now();
            mouseWheel(tile, 22, 60, 0, 120);
            compare(tile.value, 65);
            verify(Date.now() - fakeApp.scrolledAt < 100);
        }

        // Without Plasma's own way, there are commands. Nothing here may really be run.
        function test_session() {
            const session = createTemporaryObject(sessionComponent, testRoot);
            compare(fakeApp.done, ["cat /proc/uptime"]);
            compare([session.runningText, session.runningTextShort], ["On for 2 h 5 min", "On for 2 h"]);
            const pretend = {
                "canLock": true,
                "canLogout": true,
                "canSuspend": true,
                "canHibernate": false,
                "canReboot": true,
                "canShutdown": true,
                "canSwitchUser": false
            };
            const called = [];
            for (const name of ["lock", "switchUser", "requestLogout", "suspend", "hibernate", "requestReboot", "requestShutdown"])
                pretend[name] = () => called.push(name);
            session.control = pretend;
            compare(session.can.hibernate, false);
            for (const how of ["lock", "logout", "sleep", "hibernate", "restart", "shutdown", "switchUser"])
                session.leave(how);
            compare(called, ["lock", "requestLogout", "suspend", "requestReboot", "requestShutdown"]);
            compare(fakeApp.done.length, 1);
            // On its own, or a second click would do nothing while the window is still open.
            const asked = [];
            session.windows = { "activate": (name) => asked.push(name) > 3 };
            session.openSettings("network");
            verify(/kcm_networkmanagement; .* &$/.test(fakeApp.done[1]));
            session.openSettings("audio");
            compare(asked, ["kcm_networkmanagement", "org.pulseaudio.pavucontrol", "kcm_pulseaudio"]);
            compare(fakeApp.done.length, 3);
            // It is open.
            session.openSettings("all");
            compare(fakeApp.done.length, 3);
        }
    }
}
