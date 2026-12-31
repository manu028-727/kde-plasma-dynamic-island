import QtQuick
import QtTest
import "../contents/ui"
import "../contents/ui/activities"

Item {
    id: testRoot

    width: 400
    height: 200

    function i18n(text, first) {
        return first === undefined ? text : text.replace("%1", first);
    }

    function i18nc(context, text, first, second) {
        return text.replace("%1", first).replace("%2", second);
    }

    function i18np(one, many, count) {
        return (count === 1 ? one : many).replace("%1", count);
    }

    QtObject {
        id: fakeApp

        property int setupMinutes: 10
        property var started: []
        property var said: []
        property var focused: []
        readonly property QtObject focusTimer: QtObject {
            property int focusMinutes: 25
            property int breakMinutes: 5
        }

        function startFocus(kind) {
            focused = focused.concat(kind);
        }

        function startTimer(minutes) {
            started = started.concat(minutes);
        }

        function say(parts) {
            said = said.concat(parts);
        }
    }

    Component {
        id: pageComponent

        TimerSetup {
            app: fakeApp
            width: 360
            height: 170
        }
    }

    TestCase {
        property var page: null

        name: "TimerSetup"
        when: windowShown

        function initTestCase() {
            failOnWarning(/TypeError|ReferenceError/);
        }

        function init() {
            fakeApp.setupMinutes = 10;
            fakeApp.started = [];
            fakeApp.said = [];
            fakeApp.focused = [];
            page = createTemporaryObject(pageComponent, testRoot);
            page.forceActiveFocus();
            waitForRendering(page);
        }

        function test_typed() {
            compare(page.minutes, 10);
            keyClick("4");
            keyClick("5");
            compare(page.minutes, 45);
            tryCompare(fakeApp, "said", ["45 minutes"], 1500);
            keyClick(Qt.Key_Backspace);
            compare(page.minutes, 4);
            for (const digit of "99999")
                keyClick(digit);
            compare(page.minutes, 1440, "a day is enough");
            keyClick(Qt.Key_Return);
            compare(fakeApp.started, [1440]);
        }

        function test_steps() {
            keyClick(Qt.Key_Down);
            compare(page.minutes, 9);
            keyClick(Qt.Key_Up);
            keyClick(Qt.Key_Up);
            compare(page.minutes, 15);
            page.minutes = 12;
            keyClick(Qt.Key_Down);
            compare(page.minutes, 10);
            page.minutes = 1;
            keyClick(Qt.Key_Down);
            compare(page.minutes, 1);
            page.minutes = 1440;
            keyClick(Qt.Key_Up);
            compare(page.minutes, 1440);
        }

        // Typing starts anew after a change with the arrow keys.
        function test_typedAfterSteps() {
            keyClick("2");
            keyClick(Qt.Key_Up);
            compare(page.minutes, 3);
            keyClick("7");
            compare(page.minutes, 7);
        }

        function buttons() {
            const buttons = [];
            const look = (item) => {
                if (item instanceof TextButton)
                    buttons.push(item);

                Array.from(item.children).forEach(look);
            };
            look(page);
            return buttons;
        }

        function test_usualTimes() {
            compare(buttons().slice(0, 4).map((button) => button.text), ["5 min", "10 min", "15 min", "30 min"]);
            mouseClick(buttons()[2]);
            compare(fakeApp.started, [15]);
        }

        // The other timer starts here, too.
        function test_focus() {
            compare(buttons().slice(4).map((button) => button.text), ["Focus, 25 min", "Break, 5 min"]);
            mouseClick(buttons()[4]);
            mouseClick(buttons()[5]);
            compare([fakeApp.focused, fakeApp.started], [["focus", "break"], []]);
        }
    }
}
