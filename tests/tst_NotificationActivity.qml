import QtQuick
import QtTest
import "../contents/ui/activities"

// One notification after the other in the open island.
Item {
    id: testRoot

    QtObject {
        id: fakeApp

        readonly property QtObject settings: QtObject {
            property bool notificationImagesEnabled: true
            property bool notificationActivityEnabled: true
            property int notificationBodyLines: 3
        }
        readonly property QtObject island: QtObject {
            property string view: "pill"
            property string goal: "pill"
        }
        readonly property QtObject notifications: QtObject {
            property int revision: 0
            property var closed: []

            function rowOf(key) {
                revision;
                return ["a", "b"].indexOf(key);
            }
            function title(row) {
                return ["First", "Second"][row] ?? "Notification";
            }
            function appName(row) {
                return "App";
            }
            function body(row) {
                return "";
            }
            function accent(row) {
                return "red";
            }
            function appIcon(row) {
                return "mail";
            }
            function icon(row) {
                return "mail";
            }
            function image(row) {
                return null;
            }
            function isCritical(row) {
                return row === 1;
            }
            function isClosable(row) {
                return true;
            }
            function replyOf(row) {
                return null;
            }
            function actions(row) {
                return [];
            }
            function canOpen(row) {
                return true;
            }
            function hasWindow(row) {
                return false;
            }
        }
        readonly property QtObject turns: QtObject {
            property var queue: ({ "now": "", "waiting": [], "summed": [] })
            readonly property string key: queue.now
            property var pinned: []
            property string summaryTitle: "2 new notifications"
            property string summaryText: "App"

            function isCritical(key) {
                return key === "b";
            }
        }
    }

    Component {
        id: activityComponent

        NotificationActivity {
            app: fakeApp
        }
    }

    TestCase {
        name: "NotificationActivity"

        property var activity

        function turn(key) {
            fakeApp.turns.queue = { "now": key, "waiting": [], "summed": [] };
        }

        function init() {
            failOnWarning(/TypeError|ReferenceError|Binding loop/);
            turn("");
            fakeApp.island.view = "pill";
            fakeApp.island.goal = "pill";
            activity = activityComponent.createObject(testRoot);
        }

        function cleanup() {
            activity.destroy();
        }

        function test_theFirstOneIsThereAtOnce() {
            turn("a");
            compare([activity.active, activity.title, activity.presence], [true, "First", 1]);
        }

        function test_theNextOneFadesIn_data() {
            return [{ "tag": "its time is over", "goal": "notice" }, { "tag": "called back while it closes", "goal": "pill" }];
        }

        function test_theNextOneFadesIn(data) {
            turn("a");
            fakeApp.island.view = "notice";
            fakeApp.island.goal = data.goal;
            turn("b");
            // How important it is counts at once.
            compare([activity.title, activity.priority], ["First", 400]);
            tryVerify(() => activity.presence < 0.5);
            compare(activity.title, "First");
            tryCompare(activity, "title", "Second");
            verify(activity.presence < 0.3);
            tryCompare(activity, "presence", 1);
        }

        // Pushed away: for a moment there is none.
        function test_theNextOneFadesInAfterASwipe() {
            turn("a");
            fakeApp.island.view = "notice";
            fakeApp.island.goal = "notice";
            turn("");
            compare(activity.title, "First");
            turn("b");
            compare(activity.title, "First");
            tryCompare(activity, "title", "Second");
            tryCompare(activity, "presence", 1);
        }

        function test_itStaysWhileTheIslandCloses() {
            turn("a");
            fakeApp.island.view = "notice";
            turn("");
            compare([activity.active, activity.title, activity.presence], [false, "First", 1]);
        }

        function test_theSummary() {
            turn("a");
            fakeApp.island.view = "notice";
            fakeApp.island.goal = "notice";
            turn("summary");
            tryCompare(activity, "title", "2 new notifications");
            compare(activity.hasButtons, false);
        }
    }
}
