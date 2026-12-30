import QtQuick
import QtTest
import "../contents/ui/island"

Item {
    id: testRoot

    width: 400
    height: 100

    QtObject {
        id: fakeApp

        property int dismissed: 0
        readonly property QtObject island: QtObject {
            property real swipe: 0
            property bool open: true
            property string view: "notice"
            property string pillKey: "notice"
            property int settled: 0

            function settleSwipe() {
                settled++;
            }
        }
        readonly property QtObject activities: QtObject {
            readonly property QtObject notice: QtObject {
                property bool dismissable: true

                function dismiss() {
                    fakeApp.dismissed++;
                }
            }

            function providerByKey(key) {
                return notice;
            }
        }
    }

    Component {
        id: areaComponent

        SwipeArea {
            app: fakeApp
            width: 360
            height: 90
        }
    }

    TestCase {
        name: "SwipeArea"
        when: windowShown

        property SwipeArea area

        function init() {
            fakeApp.dismissed = 0;
            fakeApp.island.swipe = 0;
            fakeApp.island.settled = 0;
            area = areaComponent.createObject(testRoot);
        }

        function cleanup() {
            area?.destroy();
            wait(0);
        }

        function push(distance) {
            mousePress(area, 100, 40);
            for (let i = 1; i <= 5; ++i)
                mouseMove(area, 100 + distance * i / 5, 40, 0, Qt.LeftButton);
        }

        function test_farEnough() {
            push(200);
            compare(fakeApp.island.swipe, 200);
            mouseRelease(area, 300, 40);
            tryCompare(fakeApp, "dismissed", 1);
            compare(fakeApp.island.settled, 1);
        }

        function test_notFarEnough() {
            push(40);
            mouseRelease(area, 140, 40);
            tryCompare(fakeApp.island, "swipe", 0);
            compare(fakeApp.dismissed, 0);
        }

        // The next message would come in pushed aside.
        function test_itsWindowClosesOnTheWay_data() {
            return [
                { "tag": "still held", "distance": 60, "release": false },
                { "tag": "on its way back", "distance": 60, "release": true },
                { "tag": "on its way out", "distance": 200, "release": true }
            ];
        }

        function test_itsWindowClosesOnTheWay(data) {
            push(data.distance);
            if (data.release)
                mouseRelease(area, 100 + data.distance, 40);

            verify(fakeApp.island.swipe !== 0);
            area.destroy();
            area = null;
            wait(20);
            compare(fakeApp.island.swipe, 0);
            if (!data.release)
                mouseRelease(testRoot, 160, 40);

        }

        // What has been pushed away stays there. The island brings it back.
        function test_whatIsGoneStaysAway() {
            push(200);
            mouseRelease(area, 300, 40);
            tryCompare(fakeApp, "dismissed", 1);
            const at = fakeApp.island.swipe;
            verify(at > 200);
            area.destroy();
            area = null;
            wait(20);
            compare(fakeApp.island.swipe, at);
        }
    }
}
