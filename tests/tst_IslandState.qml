import QtQuick
import QtTest
import "../contents/ui/activities"
import "../contents/ui/island"
import "../contents/ui/placement"
import "../contents/ui/theme"

// The windows are played by this test: it answers the island's requests for a frame.
Item {
    id: testRoot

    ActivityController {
        id: testActivities

        providers: [
            ActivityProvider {
                id: level

                key: "level"
                priority: 500
                expandedSize: Qt.size(300, 76)
                autoCloseMs: 1000
            },
            ActivityProvider {
                id: notice

                key: "notice"
                priority: 200
                compactText: "A notification"
                expandedSize: Qt.size(360, 90)
                keepsTime: true
            },
            ActivityProvider {
                id: media

                key: "media"
                priority: 100
                compactText: "A song with a rather long title"
                expandedSize: Qt.size(360, 158)
                autoCloseMs: 1000
            },
            ActivityProvider {
                key: "idle"
                active: true
                compactText: "12:34"
            }
        ]
    }

    IslandMover {
        id: testMover

        screens: [{ "name": "A", "x": 0, "y": 0, "width": 1920, "height": 1080 }]
        savedText: '{"v":1,"screen":"A","spots":{"A":{"x":0.5,"y":0}}}'
        pillHeight: Theme.pillHeight
    }

    Component {
        id: islandComponent

        IslandState {
            activities: testActivities
            mover: testMover
        }
    }

    Component {
        id: spyComponent

        SignalSpy {
        }
    }

    TestCase {
        name: "IslandState"
        when: windowShown

        property IslandState island
        property SignalSpy closed
        property SignalSpy pillFrames

        function initTestCase() {
            failOnWarning(/.*/);
        }

        function init() {
            level.active = false;
            notice.active = false;
            media.active = false;
            island = createTemporaryObject(islandComponent, testRoot);
            testMover.pillWidth = Qt.binding(() => island?.pillWidth ?? 1);
            // Start with the pill as it should be, instead of waiting for it.
            island.takePill();
            wait(0);
            island.vanish();
            closed = createTemporaryObject(spyComponent, testRoot, { "target": island, "signalName": "closed" });
            pillFrames = createTemporaryObject(spyComponent, testRoot, { "target": island, "signalName": "pillFrameNeeded" });
        }

        // Draws whatever is waited for until nothing moves any more.
        function finishMoving() {
            for (let i = 0; i < 8; ++i) {
                draw();
                tryVerify(() => !island.shape.moving, 3000);
                wait(0);
                for (let j = 0; j < 2 && island.pillReturning; ++j)
                    island.pillDrawn();

                wait(0);
                if (island.nextFront === 0 && !island.shape.moving)
                    return ;

            }
        }

        function draw() {
            // A window that goes on shows its picture once. One that takes over shows it twice,
            // and for as long as the old one takes to fade.
            for (let i = 0; i < 50 && island.nextFront > 0; ++i) {
                island.stageDrawn(island.stages[island.nextFront - 1]);
                if (i > 0 && island.nextFront > 0)
                    wait(10);

            }

        }

        function frontStage() {
            return island.stages[island.front - 1];
        }

        // Or there would be nothing on the screen for a moment.
        function test_noWindowGoesBeforeTheNextIsOnScreen() {
            island.showControlCenter();
            island.stageDrawn(island.stages[0]);
            compare([island.front, island.pillShown, island.shape.moving], [0, true, false]);
            island.stageDrawn(island.stages[0]);
            compare([island.front, island.pillShown, island.shape.moving], [1, false, true]);
            finishMoving();
            media.active = true;
            island.look("media");
            draw();
            tryVerify(() => island.nextFront === 2, 3000);
            island.stageDrawn(island.stages[1]);
            compare([island.front, island.stages[0].mapped, island.stages[1].mapped], [1, true, true]);
            island.stageDrawn(island.stages[1]);
            compare([island.front, island.stages[0].mapped, island.stages[1].mapped], [2, false, true]);
        }

        // From the control center to something smaller: it starts at once, in the same window.
        function test_whatFitsNeedsNoOtherWindow() {
            island.showControlCenter();
            finishMoving();
            const stage = frontStage();
            media.active = true;
            island.look("media");
            // It has to be drawn once, so that nothing is late when it moves.
            compare([island.view, island.nextView, island.shape.moving], ["control", "media", false]);
            compare([frontStage(), island.stages[island.nextFront - 1], stage.views], [stage, stage, ["control", "media"]]);
            draw();
            compare([island.view, island.nextFront, frontStage(), island.shape.moving], ["media", 0, stage, true]);
            finishMoving();
            // Then a smaller window takes over, and the control center stays as it was.
            verify(frontStage() !== stage);
            compare([stage.mapped, stage.kept], [false, true]);
            island.goBack();
            compare([stage.mapped, island.nextView], [true, "control"]);
            finishMoving();
            compare([island.view, frontStage(), stage.kept], ["control", stage, false]);
        }

        // Plasma takes a moment to close a message. It must not come back for that long.
        function test_whatWasPushedAwayStaysAway() {
            notice.active = true;
            notice.title = "Mia";
            island.present("notice");
            finishMoving();
            island.swipe = 360;
            island.settleSwipe();
            compare(island.swipedKey, "notice");
            wait(100);
            compare(island.swipe, 360);
            notice.active = false;
            wait(0);
            finishMoving();
            compare([island.view, island.swipe], ["pill", 360]);
            tryCompare(island, "swipe", 0, 1500);
            // The next one takes its place.
            notice.active = true;
            island.present("notice");
            finishMoving();
            island.swipe = 360;
            island.settleSwipe();
            // A binding of the settled text comes first, the new message after it.
            wait(20);
            compare(island.swipe, 360);
            notice.title = "Jon";
            tryCompare(island, "swipe", 0, 100);
            // One that can't be closed comes back.
            island.swipe = 360;
            island.settleSwipe();
            tryCompare(island, "swipe", 0, 900);
            notice.title = "";
        }

        // It is not in the way while the island grows, and at once there when it gets smaller.
        function test_contentWaitsForRoom() {
            island.showControlCenter();
            draw();
            const growing = island.contentDelay;
            finishMoving();
            island.close();
            draw();
            verify(growing > 1.4 * island.contentDelay, growing + " and " + island.contentDelay);
        }

        function test_theCornersMoveAlong() {
            island.showControlCenter();
            draw();
            compare(island.shape.corner, Theme.radiusActivity);
            finishMoving();
            compare(island.shape.corner, Theme.radiusControlCenter);
        }

        function test_theWindowsSwapWithoutAGap() {
            island.click();
            // The pill stays until the next window shows the same picture.
            compare([island.goal, island.view, island.front, island.nextFront, island.pillShown], ["control", "pill", 0, 1, true]);
            compare(island.stages[0].mapped, true);
            const before = island.shape.width;
            draw();
            compare([island.view, island.front, island.pillShown], ["control", 1, false]);
            compare(island.shape.width, before);
            finishMoving();
            compare([island.shape.width, island.shape.height], [440, 560]);

            island.close();
            compare(island.stages[0].mapped, true);
            tryVerify(() => island.pillReturning, 3000);
            compare([island.pillShown, pillFrames.count, island.stages[0].mapped, closed.count], [true, 1, true, 0]);
            // Once isn't enough: only then it is on screen.
            island.pillDrawn();
            compare([island.front, island.stages[0].mapped], [1, true]);
            island.pillDrawn();
            compare([island.front, island.stages[0].mapped, closed.count], [0, false, 1]);
        }

        // Things start and stop with the goal, so it must not flicker on the way.
        function test_theGoalChangesOnce() {
            media.active = true;
            finishMoving();
            const goals = createTemporaryObject(spyComponent, testRoot, { "target": island, "signalName": "goalChanged" });
            island.click();
            finishMoving();
            compare(goals.count, 1);
            island.showControlCenter();
            finishMoving();
            compare(goals.count, 2);
            island.close();
            finishMoving();
            compare(goals.count, 3);
        }

        function test_theWindowHoldsTheWholeMovement() {
            island.click();
            draw();
            const area = frontStage().area;
            let steps = 0;
            while (island.shape.moving && steps < 400) {
                const shape = island.shape;
                verify(shape.left >= area.x - 0.01 && shape.right <= area.x + area.width + 0.01 && shape.bottom <= area.y + area.height + 0.01, `${shape.left} ${shape.right} ${shape.bottom}`);
                wait(5);
                ++steps;
            }
            verify(steps > 5);
        }

        function test_fromAnActivityToTheControlCenter() {
            media.active = true;
            finishMoving();
            island.click();
            draw();
            finishMoving();
            compare([island.view, island.front], ["media", 1]);
            island.showControlCenter();
            // The other window takes over. What was open fades here, and isn't in that one.
            compare([island.view, island.goal, island.nextFront], ["media", "control", 2]);
            compare([island.visibleView, island.stages[1].views], ["", ["control"]]);
            // Until then, that one must not cover it with an empty shape.
            compare(island.stages[1].veiled, true);
            island.stageDrawn(island.stages[1]);
            compare([island.front, island.stages[1].seen], [1, false]);
            tryCompare(island.stages[1], "veiled", false, 500);
            draw();
            compare([island.view, island.front, island.stages[0].mapped], ["control", 2, false]);
            finishMoving();
            compare(island.shape.height, 560);
        }

        // Two transparent windows that change places: together as dark as one.
        function test_transparentWindowsBlend() {
            Theme.transparency = 0.3;
            island.showControlCenter();
            compare([island.shareOf(null), island.shareOf(island.stages[0]) < 0.01], [1, true]);
            island.stageDrawn(island.stages[0]);
            const dark = [];
            const look = () => {
                if (island.front === 0 && island.nextFront === 1 && island.blended > 0)
                    dark.push(1 - (1 - 0.7 * island.shareOf(null)) * (1 - 0.7 * island.shareOf(island.stages[0])));

            };
            island.blendedChanged.connect(look);
            tryVerify(() => island.front === 1, 1500);
            island.blendedChanged.disconnect(look);
            verify(dark.length > 3);
            // The one that goes is a little late on purpose.
            dark.forEach((one) => verify(one > 0.69 && one < 0.81, one));
            compare([island.shareOf(island.stages[0]), island.pillShown], [1, false]);
            finishMoving();
            Theme.transparency = 0;
        }

        // Its size is still needed while it fades, but there may be nothing left to work it out.
        function test_whatIsOverKeepsItsSize() {
            notice.active = true;
            island.present("notice");
            finishMoving();
            notice.expandedSize = Qt.size(360, 140);
            wait(0);
            verify(island.resizing);
            finishMoving();
            compare([island.rectOf("notice").height, island.resizing], [140, false]);
            notice.active = false;
            notice.expandedSize = Qt.size(360, 90);
            wait(0);
            compare(island.rectOf("notice").height, 140);
            finishMoving();
            notice.active = true;
            wait(0);
            compare(island.rectOf("notice").height, 90);
        }

        function test_aSmallerViewGetsASmallerWindow() {
            media.active = true;
            finishMoving();
            island.announce("media");
            finishMoving();
            compare(frontStage().area.height, 158 + 6);
            notice.active = true;
            island.announce("notice");
            finishMoving();
            compare([island.view, frontStage().area.height], ["notice", 90]);
        }

        // A longer notification comes while the window for the first one is still opening.
        function test_theViewGrowsWhileItsWindowOpens() {
            notice.active = true;
            finishMoving();
            island.announce("notice");
            notice.expandedSize = Qt.size(360, 140);
            draw();
            finishMoving();
            compare([island.view, island.shape.height], ["notice", 140]);
            verify(frontStage().area.height >= 140);
            notice.expandedSize = Qt.size(360, 90);
        }

        // The pill is about to change its width, and somebody opens the control center.
        function test_aWindowNeverGrowsWhileItOpens() {
            media.active = true;
            wait(0);
            const stage = island.stages[0];
            compare([island.nextFront, stage.mapped], [1, true]);
            const sizes = [];
            stage.areaChanged.connect(() => sizes.push(stage.mapped));
            island.showControlCenter();
            compare(sizes, [false], "it gets its size while it is closed");
            compare([island.nextFront, stage.mapped], [1, true]);
            finishMoving();
            compare([island.view, island.shape.height], ["control", 560]);
        }

        function test_onlyAClickTakesTheKeyboard() {
            media.active = true;
            finishMoving();
            island.announce("media");
            compare([island.goal, island.takesFocus], ["media", false]);
            draw();
            island.showControlCenter();
            compare([island.goal, island.takesFocus], ["control", true]);
        }

        function test_twoClicksOpenTheControlCenter_data() {
            return [
                { "tag": "at once", "wait": false },
                { "tag": "after the first one has opened something", "wait": true }
            ];
        }

        function test_twoClicksOpenTheControlCenter(data) {
            media.active = true;
            finishMoving();
            island.click();
            compare(island.goal, "media");
            if (data.wait)
                draw();

            // Whatever has opened under the pointer doesn't get the second one.
            compare(island.awaitsSecondClick, true);
            island.click();
            compare([island.goal, island.awaitsSecondClick], ["control", false]);
            finishMoving();
            // Two clicks on the open control center only close it.
            island.lastClick = 0;
            island.click();
            island.click();
            compare(island.goal, "pill");
        }

        function test_closedBeforeItWasOpen() {
            island.click();
            island.close();
            compare([island.front, island.nextFront, island.stages[0].mapped, closed.count], [0, 0, false, 1]);
            island.stageDrawn(island.stages[0]);
            compare(island.front, 0);
        }

        function test_reopenedWhileClosing() {
            island.click();
            draw();
            finishMoving();
            island.close();
            wait(40);
            island.showControlCenter();
            compare([island.view, island.front, island.nextFront], ["control", 1, 0]);
            finishMoving();
            compare([island.shape.height, closed.count], [560, 0]);
        }

        function test_aLostFrameOnlyDelaysIt() {
            island.click();
            tryCompare(island, "view", "control", 2000);
        }

        function test_announcementsCloseAgain() {
            media.active = true;
            finishMoving();
            island.announce("media");
            draw();
            tryCompare(island, "goal", "pill", 3000);
        }

        function test_notWhileThePointerIsOnIt() {
            media.active = true;
            finishMoving();
            island.announce("media");
            draw();
            island.hovered = true;
            wait(1200);
            compare(island.goal, "media");
            island.hovered = false;
            tryCompare(island, "goal", "pill", 3000);
        }

        // Its time was over while the pointer was on the bubble. Nobody else ends it then.
        function test_closesAfterThePointerWasOnTheBubble() {
            media.active = true;
            finishMoving();
            island.announce("media");
            draw();
            island.bubbleHovered = true;
            wait(1200);
            compare(island.goal, "media");
            island.bubbleHovered = false;
            tryCompare(island, "goal", "pill", 3000);
        }

        // Nothing opens by itself over a full-screen window, wherever the island is.
        function test_nothingOpensByItselfOverAFullScreenWindow() {
            media.active = true;
            finishMoving();
            island.calm = true;
            island.announce("media");
            wait(50);
            compare(island.goal, "pill");
            island.click();
            draw();
            compare(island.goal, "media");
        }

        function test_whatTheUserOpenedStays() {
            media.active = true;
            finishMoving();
            island.click();
            draw();
            island.announce("media");
            wait(1200);
            compare(island.goal, "media");
        }

        function test_nothingReplacesTheControlCenter() {
            media.active = true;
            finishMoving();
            island.showControlCenter();
            draw();
            notice.active = true;
            island.announce("notice");
            compare(island.goal, "control");
        }

        function test_aLessImportantAnnouncementWaits() {
            notice.active = true;
            media.active = true;
            finishMoving();
            island.announce("notice");
            draw();
            island.announce("media");
            compare(island.goal, "notice");
        }

        function test_closesWhenItsLastActivityEnds() {
            media.active = true;
            finishMoving();
            island.click();
            draw();
            media.active = false;
            tryCompare(island, "goal", "pill", 1000);
        }

        // From the control center to one, from there to another, and back again step by step. What
        // is on the way back is never left out, not even for a moment.
        function test_backStepByStep() {
            media.active = true;
            notice.active = true;
            finishMoving();
            island.showControlCenter();
            draw();
            finishMoving();
            island.look("notice");
            compare(island.interrupted, ["control"]);
            draw();
            finishMoving();
            let left = false;
            const watch = () => {
                if (island.goal !== "notice" && !island.interrupted.includes("notice"))
                    left = true;

            };
            island.goalChanged.connect(watch);
            island.look("media");
            island.goalChanged.disconnect(watch);
            verify(!left);
            compare(island.interrupted, ["control", "notice"]);
            draw();
            finishMoving();
            island.goBack();
            draw();
            finishMoving();
            compare([island.view, island.interrupted], ["notice", ["control"]]);
            island.goBack();
            draw();
            finishMoving();
            compare([island.view, island.interrupted.length], ["control", 0]);
        }

        // As high as its tiles, but not higher than its share of the screen.
        function test_theControlCenterFollowsItsTiles() {
            island.controlCenterHeight = 300;
            island.click();
            draw();
            finishMoving();
            compare([island.view, island.shape.height], ["control", 300]);
            // Changed while it is open: it moves there.
            island.controlCenterHeight = 420;
            // What is in it still has the old size then, and not for a moment the new one.
            compare([island.resizing, island.shape.height], [true, 300]);
            wait(0);
            draw();
            finishMoving();
            compare([island.view, island.shape.height], ["control", 420]);
            island.highestShare = 0.25;
            wait(0);
            draw();
            finishMoving();
            compare(island.shape.height, Math.round(testMover.screen.height * 0.25));
            island.highestShare = 1;
            island.controlCenterHeight = 560;
        }

        function test_thePillFollowsItsContent() {
            const idle = island.pillWidth;
            const middle = island.pillRect.x + idle / 2;
            media.active = true;
            wait(0);
            // Nothing changes until the window for the movement is there. It lets clicks through.
            compare([island.pillKey, island.pillWidth, island.nextFront], ["idle", idle, 1]);
            compare(island.stages[0].onlyPill, true);
            draw();
            compare(island.pillKey, "media");
            verify(island.pillWidth > idle);
            finishMoving();
            compare([island.front, island.shape.width], [0, island.pillWidth]);
            compare(island.pillRect.x + island.pillWidth / 2, middle);
            compare(closed.count, 0);
        }

        // The volume changes while the music is open: the bar shows, then the music is back.
        function test_aHintInterruptsForAMoment() {
            notice.active = true;
            media.active = true;
            finishMoving();
            island.show("media", true);
            finishMoving();
            level.active = true;
            island.hint("level");
            finishMoving();
            compare(island.view, "level");
            level.active = false;
            wait(0);
            finishMoving();
            compare([island.view, island.interrupted.length], ["media", 0]);
        }

        // A message comes while the music is open, and the volume changes meanwhile.
        function test_theMessageAndThenTheMusicComeBack() {
            media.active = true;
            finishMoving();
            island.show("media", true);
            finishMoving();
            notice.active = true;
            island.present("notice");
            finishMoving();
            compare(island.view, "notice");
            level.active = true;
            island.hint("level");
            finishMoving();
            compare([island.view, island.interrupted], ["level", ["media", "notice"]]);
            compare(island.receptive, false);
            level.active = false;
            wait(0);
            finishMoving();
            compare([island.view, island.interrupted], ["notice", ["media"]]);
            wait(1300);
            compare(island.goal, "notice", "it doesn't close by itself");
            island.leave("notice");
            finishMoving();
            compare([island.view, island.interrupted.length], ["media", 0]);
        }

        // The volume may still count as going on when its view closes.
        function test_theMessageComesBackAfterTheVolumeHasClosed() {
            notice.active = true;
            finishMoving();
            island.present("notice");
            finishMoving();
            level.active = true;
            island.hint("level");
            finishMoving();
            compare(island.view, "level");
            tryCompare(island, "goal", "notice", 2000);
        }

        function test_lookedAtFromTheControlCenter() {
            notice.active = true;
            finishMoving();
            island.showControlCenter();
            finishMoving();
            compare(island.receptive, false);
            island.look("notice");
            finishMoving();
            compare([island.view, island.takesFocus, island.receptive], ["notice", true, true]);
            // It is dismissed.
            notice.active = false;
            wait(0);
            compare(island.goal, "control");
            // Closed by hand, nothing comes back.
            notice.active = true;
            island.look("notice");
            finishMoving();
            island.close();
            compare([island.goal, island.interrupted.length], ["pill", 0]);
        }

        function test_whatOpensInFrontOfNothingCloses() {
            notice.active = true;
            finishMoving();
            island.present("notice");
            finishMoving();
            island.leave("media");
            compare(island.goal, "notice");
            island.leave("notice");
            compare(island.goal, "pill");
        }

        function test_aHintDoesNotOpenAnything() {
            level.active = true;
            wait(0);
            island.hint("level");
            compare(island.goal, "pill");
            finishMoving();
            compare(island.pillKey, "level");
            level.active = false;
            wait(0);
            island.showControlCenter();
            finishMoving();
            level.active = true;
            island.hint("level");
            compare(island.goal, "control");
        }

        function test_hidesWhenIdle() {
            island.hidesWhenIdle = true;
            compare(island.hidden, false);
            tryCompare(island, "presence", 0, 3000);
            compare(island.hidden, true);
            media.active = true;
            wait(0);
            // There is nothing on screen to move, so the pill just appears as it should be.
            compare([island.hidden, island.pillKey, island.nextFront], [false, "media", 0]);
            tryCompare(island, "presence", 1, 1000);
            media.active = false;
            wait(0);
            finishMoving();
            compare(island.hidden, false);
            // The microphone's dot keeps it there.
            island.hasMore = true;
            wait(1800);
            compare(island.hidden, false);
            island.hasMore = false;
            tryCompare(island, "hidden", true, 3000);
            // It can still be opened with a shortcut.
            island.toggleControlCenter();
            compare([island.hidden, island.goal], [false, "control"]);
        }

        function test_nothingOpensWhileBlocked() {
            media.active = true;
            island.blocked = true;
            island.announce("media");
            island.click();
            compare([island.front, island.nextFront, island.goal], [0, 0, "pill"]);
            // The pill still changes, without a movement.
            tryCompare(island, "pillKey", "media", 1000);
            compare(island.nextFront, 0);
        }

        function test_vanishesAtOnce() {
            island.click();
            draw();
            island.vanish();
            compare([island.front, island.view, island.stages[0].mapped, closed.count], [0, "pill", false, 1]);
        }
    }
}
