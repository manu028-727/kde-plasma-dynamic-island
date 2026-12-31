import QtQuick
import QtTest
import "../contents/ui"
import "../contents/ui/pill"

// What a finger does differently from the pointer.
Item {
    id: testRoot

    width: 300
    height: 300

    Flickable {
        id: page

        anchors.fill: parent
        contentWidth: width
        contentHeight: 900

        SlideArea {
            id: slider

            property real value: -1
            property int finished: 0

            y: 100
            width: 300
            height: 60
            elsewhere: (point) => point.x < 40
            onSlid: (mouse) => value = Math.round(mouse.x)
            onDone: finished++
            onTapped: taps.count++
        }
    }

    QtObject {
        id: taps

        property int count: 0
    }

    QtObject {
        id: fakeMover

        property string phase: ""
        readonly property bool lifted: phase !== ""
        property int dropped: 0
        property int canceled: 0

        function lift(point) {
            phase = "dragging";
        }

        function dragTo(point) {
        }

        function drop() {
            if (phase === "dragging")
                dropped++;

            phase = "";
        }

        function cancel() {
            if (phase === "dragging")
                canceled++;

            phase = "";
        }
    }

    QtObject {
        id: fakeApp

        signal said(string text)

        property int clicks: 0
        property string unreadText: ""
        property bool cameraShown: false
        property bool microphoneShown: false
        readonly property QtObject island: QtObject {
            property real swipe: 0
            property bool open: false
            property string view: "pill"
            property string pillKey: "idle"
            property string bubbleKey: "media"

            function click() {
                fakeApp.clicks++;
            }

            function clickBubble() {
                fakeApp.clicks++;
            }
        }
        readonly property QtObject activities: QtObject {
            property string title: ""
            property string subtitle: ""

            function providerByKey(key) {
                return null;
            }
        }
    }

    Component {
        id: pillComponent

        PillGestures {
            app: fakeApp
            mover: fakeMover
            width: 120
            height: 36
        }
    }

    Component {
        id: bubbleComponent

        BubbleGestures {
            app: fakeApp
            mover: fakeMover
            width: 36
            height: 36
        }
    }

    SignalSpy {
        id: menus

        signalName: "menuRequested"
    }

    TestCase {
        id: test

        name: "Touch"
        when: windowShown

        function init() {
            page.contentHeight = 900;
            page.contentY = 0;
            slider.value = -1;
            slider.finished = 0;
            taps.count = 0;
            fakeApp.clicks = 0;
            fakeMover.phase = "";
            fakeMover.dropped = 0;
            fakeMover.canceled = 0;
        }

        function pull(item, x, y, dx, dy, hold = 0) {
            const finger = touchEvent(item);
            finger.press(0, item, x, y).commit();
            wait(hold);
            for (let i = 1; i <= 12; i++) {
                finger.move(0, item, x + dx * i / 12, y + dy * i / 12).commit();
                wait(10);
            }
            finger.release(0, item, x + dx, y + dy).commit();
        }

        function test_scrollingOverASlider() {
            // In the page's own coordinates, because the slider moves along.
            pull(page, 200, 130, 4, -90);
            verify(page.contentY > 40, "scrolled to " + page.contentY);
            compare(slider.value, -1);
            compare(slider.finished, 0);
        }

        function test_slidingWithAFinger() {
            pull(slider, 100, 30, 120, 10);
            compare(page.contentY, 0);
            compare(slider.value, 220);
            compare(slider.finished, 1);
        }

        // There is nothing to scroll, so nobody takes the finger away from the slider.
        function test_aFingerGoingUp() {
            page.contentHeight = page.height;
            pull(slider, 180, 30, 3, -80);
            compare(slider.value, -1);
            compare(slider.finished, 0);
            // Not even when it then goes along it.
            const finger = touchEvent(slider);
            finger.press(0, slider, 100, 30).commit();
            finger.move(0, slider, 100, 60).commit();
            // Or both movements become one.
            wait(50);
            finger.move(0, slider, 180, 60).commit();
            finger.release(0, slider, 180, 60).commit();
            compare(slider.value, -1);
            page.contentHeight = 900;
            pull(slider, 180, 30, 0, 0);
            compare(slider.value, 180);
        }

        function test_tappingWithAFinger() {
            pull(slider, 180, 30, 0, 0);
            compare(slider.value, 180);
            compare(slider.finished, 1);
        }

        function test_tappingWhatIsElsewhere() {
            pull(slider, 20, 30, 0, 0);
            compare(taps.count, 1);
            compare(slider.value, -1);
            pull(slider, 20, 30, 100, 0);
            compare(taps.count, 1);
            compare(slider.value, 120);
        }

        function test_thePointerSetsItAtOnce() {
            mousePress(slider, 150, 30);
            compare(slider.value, 150);
            mouseMove(slider, 160, 90, -1, Qt.LeftButton);
            compare(slider.value, 160);
            mouseRelease(slider, 160, 90);
            compare(slider.finished, 1);
            compare(page.contentY, 0);
        }

        function test_thePointerDoesNotScroll() {
            mousePress(slider, 150, 30);
            for (let y = 30; y > -60; y -= 10)
                mouseMove(slider, 150, y, 10, Qt.LeftButton);
            mouseRelease(slider, 150, -60);
            compare(page.contentY, 0);
            compare(slider.value, 150);
        }

        function gestures_data() {
            return [{
                "tag": "pill",
                "component": pillComponent
            }, {
                "tag": "bubble",
                "component": bubbleComponent
            }];
        }

        function begin(data, locked) {
            const area = createTemporaryObject(data.component, testRoot, {
                "locked": locked
            });
            menus.target = area;
            menus.clear();
            return area;
        }

        function test_holdingOpensTheMenu_data() {
            return gestures_data();
        }

        function test_holdingOpensTheMenu(data) {
            for (const locked of [false, true]) {
                const area = begin(data, locked);
                pull(area, 18, 18, 2, 1, 500);
                compare(menus.count, 1);
                compare(fakeMover.phase, "");
                compare(fakeMover.dropped, 0);
                compare(fakeApp.clicks, 0);
            }
        }

        function test_holdingAndMoving_data() {
            return gestures_data();
        }

        function test_holdingAndMoving(data) {
            const area = begin(data, false);
            pull(area, 18, 18, 60, 30, 500);
            compare(menus.count, 0);
            compare(fakeMover.dropped, 1);
        }

        function test_tapping_data() {
            return gestures_data();
        }

        function test_tapping(data) {
            pull(begin(data, false), 18, 18, 0, 0);
            compare(menus.count, 0);
            compare(fakeApp.clicks, 1);
        }

        function test_thePointerGetsNoMenu_data() {
            return gestures_data();
        }

        function test_thePointerGetsNoMenu(data) {
            const area = begin(data, false);
            mousePress(area, 18, 18);
            wait(500);
            compare(fakeMover.phase, "dragging");
            mouseRelease(area, 18, 18);
            compare(menus.count, 0);
            compare(fakeMover.dropped, 1);
        }
    }
}
