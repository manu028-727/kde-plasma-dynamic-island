import QtQuick
import QtTest
import "../contents/ui/activities"
import "../contents/ui/island"

Item {
    id: testRoot

    ActivityController {
        id: testActivities

        providers: [
            ActivityProvider {
                id: notice

                key: "notice"
                priority: 200
                autoCloseMs: 1000
            },
            ActivityProvider {
                id: media

                key: "media"
                priority: 100
                autoCloseMs: 1000
            },
            ActivityProvider {
                key: "idle"
                active: true
            }
        ]
    }

    Component {
        id: islandComponent

        IslandState {
            activities: testActivities
        }
    }

    Component {
        id: spyComponent

        SignalSpy {
        }
    }

    TestCase {
        name: "IslandState"

        property IslandState island
        property SignalSpy popupFrame
        property SignalSpy pillFrame
        property SignalSpy closed

        function initTestCase() {
            failOnWarning(/.*/);
        }

        function init() {
            notice.active = false;
            media.active = false;
            island = createTemporaryObject(islandComponent, testRoot);
            popupFrame = createTemporaryObject(spyComponent, testRoot, {target: island, signalName: "popupFrameNeeded"});
            pillFrame = createTemporaryObject(spyComponent, testRoot, {target: island, signalName: "pillFrameNeeded"});
            closed = createTemporaryObject(spyComponent, testRoot, {target: island, signalName: "closed"});
        }

        function open() {
            island.pillClicked();
            island.popupDrawn();
        }

        function test_theWindowsSwapWithoutAGap() {
            island.pillClicked();
            compare([island.page, island.mapped, island.open, island.pillHidden, popupFrame.count], ["control", true, false, false, 1]);
            island.popupDrawn();
            compare([island.open, island.pillHidden], [true, true]);

            island.pillClicked();
            compare([island.mapped, island.open, island.pillHidden], [true, false, true]);
            island.shrunk();
            compare([island.mapped, island.pillHidden, pillFrame.count, closed.count], [true, false, 1, 0]);
            island.pillDrawn();
            compare([island.mapped, closed.count], [false, 1]);
        }

        function test_aLostFrameOnlyDelaysIt() {
            island.pillClicked();
            tryCompare(island, "open", true, 2000);
        }

        function test_onlyAClickTakesTheKeyboard() {
            media.active = true;
            island.announce("media");
            compare([island.page, island.activity, island.takesFocus], ["activity", "media", false]);
            island.popupDrawn();
            island.showControlCenter();
            compare([island.page, island.takesFocus], ["control", true]);
        }

        function test_closedBeforeItWasOpen() {
            island.pillClicked();
            island.pillClicked();
            compare([island.mapped, island.open, closed.count], [false, false, 1]);
            island.popupDrawn();
            compare(island.open, false);
        }

        function test_reopenedWhileClosing() {
            open();
            island.close();
            island.shrunk();
            island.showControlCenter();
            compare([island.open, island.pillHidden, island.handover], [true, true, ""]);
            island.pillDrawn();
            compare([island.mapped, closed.count], [true, 0]);
        }

        function test_announcementsCloseAgain() {
            media.active = true;
            island.announce("media");
            island.popupDrawn();
            tryCompare(island, "open", false, 3000);
        }

        function test_aLessImportantAnnouncementWaits() {
            notice.active = true;
            media.active = true;
            island.announce("notice");
            island.popupDrawn();
            island.announce("media");
            compare(island.activity, "notice");
        }

        function test_nothingIsAnnouncedForAnInactiveActivity() {
            island.announce("media");
            compare(island.mapped, false);
        }

        function test_closesWhenItsLastActivityEnds() {
            media.active = true;
            open();
            compare([island.page, island.open], ["activity", true]);
            media.active = false;
            compare(island.open, false);
        }

        function test_nothingOpensWhileBlocked() {
            media.active = true;
            island.blocked = true;
            island.announce("media");
            island.pillClicked();
            compare(island.mapped, false);
        }
    }
}
