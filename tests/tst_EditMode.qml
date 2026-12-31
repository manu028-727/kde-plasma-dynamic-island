import QtQuick
import QtTest
import "../contents/ui"
import "../contents/ui/controlcenter"

// Arranging the tiles, on the real page: with the mouse, a finger and the keyboard.
Item {
    id: testRoot

    width: 480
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

    ControlLayout {
        id: layout

        onSaveRequested: (text) => savedText = text
        onPresetsSaveRequested: (text) => presetsText = text
    }

    TileDrag {
        id: tileDrag

        layout: layout
    }

    // Stands in for main.qml.
    QtObject {
        id: fakeApp

        property real controlCenterScroll: 0
        property double scrolledAt: 0
        property string wantedTile: ""
        property var done: []
        readonly property alias layout: layout
        readonly property alias tileDrag: tileDrag
        readonly property var turns: ({ "unread": 0, "pinned": [] })
        readonly property QtObject island: QtObject {
            property bool menuOpen: false
        }
        readonly property QtObject session: QtObject {
            property string userName: "Samantha"
            property string hostName: "computer"
            property string runningText: "On for 2 d 3 h"
            property string runningTextShort: "On for 2 d"
            property url face
            property var can: ({ "lock": true, "switchUser": false, "logout": false, "sleep": true, "hibernate": false, "restart": false, "shutdown": true })

            function leave(how) {
                fakeApp.done = fakeApp.done.concat(how);
            }

            function openSettings(page) {
                fakeApp.done = fakeApp.done.concat("settings " + page);
            }
        }
        readonly property QtObject audio: QtObject {
            property bool available: true
            property bool muted: false
            property int percent: 50
            property int maximum: 100

            function setPercent(value) {
                percent = value;
            }

            function toggleMute() {
                muted = !muted;
            }
        }
        readonly property QtObject brightness: QtObject {
            property bool darkModeAvailable: true
            property bool dark: false

            function toggleDark() {
                dark = !dark;
            }
        }
    }

    Component {
        id: pageComponent

        ControlCenterPage {
            app: fakeApp
            width: 440
            height: layout.pageHeight
        }
    }

    TestCase {
        id: testCase

        property var page: null

        name: "EditMode"
        when: windowShown

        function initTestCase() {
            failOnWarning(/TypeError|ReferenceError|Binding loop|Unable to assign/);
        }

        // Two rows with two tiles in each, and a wide one below them.
        function init() {
            layout.endEdit();
            layout.forget();
            tileDrag.reset();
            layout.presetsText = "";
            layout.savedText = JSON.stringify([
                { "id": "theme", "w": 4, "h": 2, "col": 0, "row": 0, "v": 2 },
                { "id": "appearanceMode", "w": 4, "h": 2, "col": 4, "row": 0, "v": 2 },
                { "id": "volume", "w": 4, "h": 1, "col": 0, "row": 2, "v": 2 },
                { "id": "settings", "w": 4, "h": 1, "col": 4, "row": 2, "v": 2 },
                { "id": "userPower", "w": 8, "h": 2, "col": 0, "row": 3, "v": 2 }
            ]);
            fakeApp.done = [];
            fakeApp.audio.percent = 50;
            fakeApp.controlCenterScroll = 0;
            page = createTemporaryObject(pageComponent, testRoot);
            waitForRendering(page);
            wait(30);
        }

        function edit() {
            layout.beginEdit();
            tryCompare(layout, "editPresence", 1, 1000);
            wait(20);
        }

        function all(item, matches, found = []) {
            for (let i = 0; i < item.children.length; ++i) {
                if (matches(item.children[i]))
                    found.push(item.children[i]);

                all(item.children[i], matches, found);
            }
            return found;
        }

        function card(id) {
            return page.cardOf(id);
        }

        function called(name) {
            return all(page, (item) => item.visible && item.Accessible.name === name)[0] ?? null;
        }

        function placeOf(id) {
            const tile = layout.tiles.find((one) => one.id === id);
            return tile ? [tile.col, tile.row, tile.w, tile.h] : null;
        }

        // From the middle of a tile, or from another point of it, by so many pixels.
        function carry(item, dx, dy, x = item.width / 2, y = item.height / 2, letGo = true) {
            const from = item.mapToItem(page, x, y);
            mousePress(page, from.x, from.y);
            for (let i = 1; i <= 10; ++i) {
                mouseMove(page, from.x + dx * i / 10, from.y + dy * i / 10);
                wait(5);
            }
            if (letGo)
                mouseRelease(page, from.x + dx, from.y + dy);

        }

        function settle() {
            tryVerify(() => !all(page, (item) => item instanceof ModuleCard).some((one) => one.lifted > 0 || Math.abs(one.x - one.place.col * tileDrag.pitch) > 0.1 || Math.abs(one.width - one.room.width) > 0.1), 1500);
        }

        // The view with the tiles in it.
        function grid() {
            return all(page, (item) => item instanceof Flickable && item.contentItem.children[0] === card("theme")?.parent)[0];
        }

        // On the page for adding tiles, where one may have to scroll to it.
        function entry(name) {
            const gallery = all(page, (item) => item instanceof TileGallery)[0];
            tryCompare(gallery, "opacity", 1);
            const found = all(gallery, (item) => item.moduleId !== undefined && item.Accessible.name === name)[0];
            verify(found, name);
            found.forceActiveFocus();
            wait(20);
            return found;
        }

        // What is in the tiles can be seen, but not used.
        function test_theRealTiles() {
            mouseClick(card("appearanceMode"));
            compare(fakeApp.brightness.dark, true);
            const before = [card("theme"), card("userPower")];
            edit();
            // They are still the same items, in the same place.
            compare([card("theme"), card("userPower")], before);
            compare([card("theme").tile.visible, card("theme").tile.opacity], [true, 1]);
            mouseClick(card("appearanceMode"));
            compare([fakeApp.brightness.dark, layout.chosenId], [true, "appearanceMode"]);
            mouseClick(called("Lock"));
            compare(fakeApp.done, []);
            mouseWheel(card("volume"), 60, 20, 0, 120);
            mouseClick(card("volume"), 150, 20);
            compare(fakeApp.audio.percent, 50);
            layout.endEdit();
            tryCompare(layout, "editPresence", 0, 1000);
            wait(20);
            mouseWheel(card("volume"), 60, 20, 0, 120);
            verify(fakeApp.audio.percent !== 50);
        }

        function test_moving() {
            edit();
            const theme = card("theme");
            carry(theme, 208, 0, 60, 40, false);
            // It is under the pointer, and the other one has made room.
            tryVerify(() => tileDrag.place.col === 4);
            compare(tileDrag.heldId, "theme");
            verify(Math.abs(theme.x - 208) < 5, theme.x);
            compare(placeOf("theme"), [0, 0, 4, 2]);
            tryVerify(() => card("appearanceMode").x < 1);
            mouseRelease(page, 0, 0);
            compare([placeOf("theme"), placeOf("appearanceMode")], [[4, 0, 4, 2], [0, 0, 4, 2]]);
            settle();
            compare(card("theme"), theme);
            // The rest is where it was.
            compare([placeOf("volume"), placeOf("userPower")], [[0, 2, 4, 1], [0, 3, 8, 2]]);
            layout.undo();
            compare(placeOf("theme"), [0, 0, 4, 2]);
        }

        function test_nothingHappensWithoutAWay() {
            edit();
            const before = layout.savedText;
            carry(card("theme"), 14, 6);
            compare([layout.savedText, layout.undoable], [before, false]);
            // The island closes meanwhile.
            carry(card("theme"), 208, 0, 60, 40, false);
            tileDrag.reset();
            layout.endEdit();
            mouseRelease(page, 0, 0);
            compare([layout.savedText, tileDrag.busy], [before, false]);
            settle();
        }

        function test_resizing_data() {
            return [
                { "tag": "right edge", "id": "theme", "x": 198, "y": 48, "dx": -104, "dy": 0, "place": [0, 0, 2, 2] },
                { "tag": "left edge", "id": "appearanceMode", "x": 2, "y": 48, "dx": 104, "dy": 0, "place": [6, 0, 2, 2] },
                { "tag": "bottom edge", "id": "userPower", "x": 200, "y": 94, "dx": 0, "dy": 52, "place": [0, 3, 8, 3] },
                { "tag": "right corner", "id": "theme", "x": 197, "y": 93, "dx": -52, "dy": -52, "place": [0, 0, 3, 1] },
                { "tag": "left corner", "id": "appearanceMode", "x": 3, "y": 93, "dx": 52, "dy": 52, "place": [5, 0, 3, 3] },
                // Not more than three rows, and not less than a column.
                { "tag": "too much", "id": "userPower", "x": 200, "y": 94, "dx": 0, "dy": 400, "place": [0, 3, 8, 3] },
                { "tag": "too little", "id": "theme", "x": 198, "y": 48, "dx": -400, "dy": 0, "place": [0, 0, 1, 2] }
            ];
        }

        function test_resizing(data) {
            edit();
            const one = card(data.id);
            mouseMove(one, data.x, data.y);
            carry(one, data.dx, data.dy, data.x, data.y, false);
            compare([tileDrag.resizedId, tileDrag.heldId], [data.id, ""]);
            // What is seen now is what it will be.
            compare([one.place.col, one.place.row, one.place.w, one.place.h], data.place);
            verify(placeOf(data.id).join() !== data.place.join());
            tryVerify(() => one.tile.opacity === 1);
            mouseRelease(page, 0, 0);
            // It has its final look already.
            wait(40);
            compare(one.tile.opacity, 1);
            compare(placeOf(data.id), data.place);
            // It glides from where it was let go, and never the other way.
            const way = [Math.abs(one.x - one.place.col * tileDrag.pitch), Math.abs(one.width - one.room.width)];
            for (let i = 0; i < 12; ++i) {
                const now = [Math.abs(one.x - one.place.col * tileDrag.pitch), Math.abs(one.width - one.room.width)];
                verify(now[0] <= way[0] + 0.1 && now[1] <= way[1] + 0.1, now + " after " + way);
                [way[0], way[1]] = now;
                wait(10);
            }
            settle();
            tryVerify(() => one.tile.opacity === 1);
            compare([one.tile.width, one.tile.height], [one.room.width, one.room.height]);
            layout.undo();
            settle();
        }

        // It follows the pointer between two sizes, and the others make room at once.
        function test_whileItIsResized() {
            edit();
            const one = card("theme");
            carry(one, -30, 0, 198, 48, false);
            compare(one.width, 200 - 30);
            compare(one.place.w, 3);
            mouseMove(page, 16 + 198 - 10, 60);
            compare([one.width, one.place.w], [190, 4]);
            // Wider, over its neighbour, which goes down.
            mouseMove(page, 16 + 198 + 104, 60);
            compare(one.place.w, 6);
            verify(card("appearanceMode").place.row > 0);
            // And comes back.
            mouseMove(page, 16 + 198, 60);
            compare([one.place.w, card("appearanceMode").place.row], [4, 0]);
            mouseRelease(page, 0, 0);
            compare(layout.undoable, false);
        }

        function test_readyMadeSizes() {
            edit();
            mouseClick(card("theme"));
            compare(layout.chosenId, "theme");
            const strip = all(page, (item) => item instanceof SizeStrip)[0];
            tryCompare(strip, "opacity", 1);
            const small = called("2 wide, 2 high");
            verify(small);
            mouseClick(small);
            compare([placeOf("theme"), small.current], [[0, 0, 2, 2], true]);
            // Beside it: only that goes.
            mouseClick(page, 5, 5);
            compare([layout.chosenId, layout.editing], ["", true]);
            mouseClick(card("theme"));
            mouseClick(card("theme"));
            compare(layout.chosenId, "");
        }

        function test_hiding() {
            edit();
            const one = card("volume");
            const minus = all(one, (item) => item.Accessible.name === "Hide this tile")[0];
            compare(minus.visible, false);
            mouseMove(page, 5, 5);
            mouseMove(one, 100, 20);
            tryVerify(() => minus.visible);
            mouseClick(minus);
            tryVerify(() => placeOf("volume") === null);
            compare(card("volume"), null);
            layout.undo();
            compare(placeOf("volume"), [0, 2, 4, 1]);
            verify(card("volume"));
            // Without the edit mode, as from its menu.
            layout.endEdit();
            page.hideTile("volume");
            tryVerify(() => placeOf("volume") === null);
            compare(layout.undoable, true);
        }

        function test_adding() {
            layout.hide("theme");
            edit();
            mouseClick(called("Add tiles"));
            compare(layout.panel, "add");
            compare(entry("Batteries").Accessible.description, "Of the computer, the mouse, the phone and more");
            // It goes to the first gap, and its sizes are offered.
            mouseClick(entry("Theme"));
            compare([placeOf("theme"), layout.panel, layout.chosenId], [[0, 0, 2, 2], "", "theme"]);
            tryVerify(() => card("theme").opacity === 1);
        }

        // Pulled out of the page with the others.
        function test_pullingOneOut() {
            layout.hide("settings");
            edit();
            mouseClick(called("Add tiles"));
            const from = entry("Settings").mapToItem(page, 50, 20);
            mousePress(page, from.x, from.y);
            for (let i = 1; i <= 12; ++i) {
                mouseMove(page, from.x + (60 - from.x) * i / 12, from.y + (60 - from.y) * i / 12);
                wait(5);
            }
            compare([tileDrag.heldId, layout.panel, placeOf("settings")], ["settings", "", null]);
            tryVerify(() => card("settings") !== null && card("settings").opacity === 1);
            mouseRelease(page, 60, 60);
            compare([tileDrag.busy, placeOf("settings").slice(2)], [false, [2, 1]]);
            verify(placeOf("settings")[1] < 2);
            settle();
        }

        function test_withTheKeyboard() {
            page.edit(true);
            tryVerify(() => card("theme").activeFocus);
            keyClick(Qt.Key_Right);
            compare([placeOf("theme"), placeOf("appearanceMode")], [[4, 0, 4, 2], [0, 0, 4, 2]]);
            verify(card("theme").activeFocus);
            keyClick(Qt.Key_Down, Qt.ShiftModifier);
            compare(placeOf("theme"), [4, 0, 4, 3]);
            // From tile to tile in the order in which one reads, never into them.
            const order = [];
            for (let i = 0; i < 4; ++i) {
                order.push(all(page, (item) => item instanceof ModuleCard && item.activeFocus)[0]?.moduleId);
                keyClick(Qt.Key_Tab);
            }
            compare(order, ["theme", "volume", "settings", "userPower"]);
            // Then the bar.
            verify(called("Undo").activeFocus);
            keyClick(Qt.Key_Backtab);
            verify(card("userPower").activeFocus);
            keyClick(Qt.Key_Delete);
            tryVerify(() => placeOf("userPower") === null);
            verify(card("settings").activeFocus);
            keyClick(Qt.Key_Z, Qt.ControlModifier);
            verify(placeOf("userPower") !== null);
        }

        // Another one takes over while the island gets higher.
        function test_theKeyboardComesAlong() {
            page.edit(true);
            tryVerify(() => card("theme").activeFocus);
            const next = createTemporaryObject(pageComponent, testRoot, { "leading": false });
            waitForRendering(next);
            page.leading = false;
            next.leading = true;
            tryVerify(() => next.cardOf("theme").activeFocus);
            next.leading = false;
            page.leading = true;
            tryVerify(() => card("theme").activeFocus);
        }

        // It looks the same from its first moment.
        function test_anotherPageTakesOver() {
            edit();
            const next = createTemporaryObject(pageComponent, testRoot, { "leading": false });
            const cards = all(next, (item) => item instanceof ModuleCard);
            compare(cards.length, 5);
            for (const one of cards) {
                const same = card(one.moduleId);
                compare([one.opacity, one.x, one.y, one.width, one.tile.opacity], [1, same.x, same.y, same.width, 1]);
            }
            // One that is new fades in, in both.
            layout.hide("volume");
            layout.undo();
            tryVerify(() => card("volume")?.opacity === 1);
        }

        // One that moves at once scrolls. To take hold of a tile, it rests on it for a moment.
        function test_withAFinger() {
            page.height = 180;
            edit();
            const view = grid();
            const theme = card("theme");
            const touch = touchEvent(page);
            touch.press(0, page, 80, 80).commit();
            for (let y = 75; y >= 30; y -= 5) {
                wait(10);
                touch.move(0, page, 80, y).commit();
            }
            touch.release(0, page, 80, 30).commit();
            compare([tileDrag.busy, layout.undoable], [false, false]);
            verify(view.contentY > 10, view.contentY);
            tryCompare(view, "moving", false, 3000);
            view.contentY = 0;
            touch.press(0, page, 80, 60).commit();
            wait(400);
            compare(tileDrag.heldId, "theme");
            for (let x = 90; x <= 290; x += 20) {
                wait(10);
                touch.move(0, page, x, 60).commit();
            }
            wait(150);
            touch.release(0, page, 290, 60).commit();
            compare(placeOf("theme"), [4, 0, 4, 2]);
        }

        // Two large ones, as in a list. The one in the hand gets smaller, so that the other can be
        // seen, and that one makes room after a short way.
        function test_movingALargeOne() {
            layout.savedText = JSON.stringify([
                { "id": "theme", "w": 8, "h": 2, "col": 0, "row": 0, "v": 2 },
                { "id": "settings", "w": 8, "h": 6, "col": 0, "row": 2, "v": 2 },
                { "id": "appearanceMode", "w": 8, "h": 4, "col": 0, "row": 8, "v": 2 }
            ]);
            page.height = 400;
            edit();
            settle();
            const view = grid();
            view.contentY = view.contentHeight - view.height;
            const one = card("appearanceMode");
            const at = one.mapToItem(page, 200, 60);
            mousePress(page, at.x, at.y);
            for (let i = 1; i <= 12; ++i) {
                mouseMove(page, at.x, at.y - 5 * i);
                wait(5);
            }
            compare(tileDrag.heldId, "appearanceMode");
            verify(tileDrag.heldScale < 0.7, tileDrag.heldScale);
            tryVerify(() => card("settings").place.row === 6);
            compare(one.place.row, 2);
            // The page moves along, because the tile is at its edge, long before the pointer is.
            mouseMove(page, at.x, at.y - 145);
            tryVerify(() => view.contentY < 150, 3000);
            mouseRelease(page, at.x, at.y - 145);
            compare(layout.tiles.map((tile) => tile.id + tile.row).sort(), ["appearanceMode2", "settings6", "theme0"]);
            settle();
            compare(one.lifted, 0);
        }

        // Near the edge, the page moves along under the tile.
        function test_scrollingAlong() {
            page.height = 200;
            edit();
            const view = grid();
            carry(card("theme"), 0, 90, 60, 40, false);
            tryVerify(() => view.contentY > 60, 3000);
            mouseMove(page, 76, 20);
            tryVerify(() => view.contentY < 5, 3000);
            mouseRelease(page, 76, 20);
            settle();
        }
    }
}
