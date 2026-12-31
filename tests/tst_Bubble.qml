import QtQuick
import QtTest
import "../contents/ui/activities"
import "../contents/ui/island"
import "../contents/ui/placement"
import "../contents/ui/theme"

// Two things at once. The windows are played by this test: it answers the island's requests.
Item {
    id: testRoot

    ActivityController {
        id: testActivities

        sharing: true
        providers: [
            ActivityProvider {
                id: level

                key: "level"
                priority: 500
                compactText: "Volume and a rather long text"
                expandedSize: Qt.size(300, 76)
                autoCloseMs: 1000
            },
            ActivityProvider {
                id: timer

                key: "timer"
                priority: 320
                lasts: true
                ringFit: 2
                compactText: "18 min"
                expandedSize: Qt.size(360, 92)
                autoCloseMs: 1000
            },
            ActivityProvider {
                id: notice

                key: "notice"
                priority: 200
                expandedSize: Qt.size(360, 104)
                keepsTime: true
            },
            ActivityProvider {
                id: media

                key: "media"
                priority: 100
                lasts: true
                compactText: "A song"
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
        pillWidth: 100
        pillHeight: Theme.pillHeight
    }

    Component {
        id: islandComponent

        IslandState {
            activities: testActivities
            mover: testMover
            onPillFrameNeeded: testCase.asked.push("pill")
            onBubbleFrameNeeded: testCase.asked.push("bubble")
        }
    }

    Component {
        id: motionComponent

        BubbleMotion {
        }
    }

    TestCase {
        id: testCase

        property IslandState island: null
        property var asked: []

        name: "Bubble"
        when: windowShown

        function at(x, y) {
            testMover.savedText = JSON.stringify({ "v": 1, "screen": "A", "spots": { "A": { "x": x, "y": y } } });
        }

        function init() {
            for (const one of [level, timer, notice, media])
                one.active = false;
            testActivities.hiddenKey = "";
            testActivities.swapped = "";
            at(0.5, 0);
            asked = [];
            island = createTemporaryObject(islandComponent, testRoot);
            testMover.pillWidth = Qt.binding(() => island?.pillWidth ?? 100);
            wait(0);
            rest();
        }

        // Every window draws as soon as it is asked, until nothing moves any more.
        function rest() {
            for (let i = 0; i < 400; ++i) {
                if (island.nextFront > 0)
                    island.stageDrawn(island.stages[island.nextFront - 1]);

                const now = asked;
                asked = [];
                now.forEach((which) => which === "pill" ? island.pillDrawn() : island.bubbleDrawn());
                wait(5);
                if (island.nextFront === 0 && asked.length === 0 && !island.shape.moving && !island.bubble.moving && !island.trade.active && !island.pillReturning && !island.bubbleReturning) {
                    wait(0);
                    if (island.nextFront === 0 && !island.shape.moving && !island.bubble.moving && !island.trade.active)
                        return ;
                }
            }
            fail("the island never comes to rest");
        }

        function both() {
            media.active = true;
            timer.active = true;
            wait(0);
            rest();
        }

        // While the island itself moves, nobody would see it leave.
        function test_waitsForTheIsland() {
            const motion = createTemporaryObject(motionComponent, testRoot);
            const go = (ms) => {
                for (let i = 0; i < ms / 10; ++i)
                    motion.step(10);

            };
            motion.moveTo(true, 300);
            go(290);
            compare([motion.moving, motion.out, motion.apart], [true, true, 0]);
            // Called back before it has left.
            motion.moveTo(false);
            go(1000);
            compare([motion.moving, motion.apart], [false, 0]);
            motion.moveTo(true);
            let time = 0;
            let furthest = 0;
            let broken = 0;
            let last = 0;
            while (motion.moving && time < 3000) {
                motion.step(10);
                time += 10;
                furthest = Math.max(furthest, motion.apart);
                verify(Math.abs(motion.apart - last) < 0.06, "no large steps: " + motion.apart);
                last = motion.apart;
                if (motion.apart > 0.93 && broken === 0)
                    broken = time;

            }
            compare(motion.apart, 1);
            verify(furthest > 1 && furthest < 1.05, furthest);
            // The neck is there for long enough to be seen.
            verify(broken > 250, broken);
        }

        function test_comesOutAndGoesBackIn() {
            media.active = true;
            wait(0);
            rest();
            compare([island.pillKey, island.bubbleKey, island.bubbleShown], ["media", "", false]);
            const pill = island.pillRect;
            timer.active = true;
            wait(0);
            // A stage draws it, with room for the bubble. Nothing has changed until it is there.
            compare([island.nextFront, island.stages[0].bubble, island.bubbleKey], [1, true, ""]);
            verify(island.stages[0].area.x + island.stages[0].area.width >= pill.x + pill.width + Theme.bubbleGap + island.bubbleSize);
            rest();
            compare([island.front, island.pillKey, island.bubbleKey, island.bubbleShown, island.bubble.apart], [0, "media", "timer", true, 1]);
            // The pill hasn't moved.
            compare(island.pillRect, pill);
            compare([island.bubbleRect.x, island.bubbleRect.y], [pill.x + pill.width + Theme.bubbleGap, pill.y]);
            timer.active = false;
            wait(0);
            rest();
            compare([island.front, island.bubbleKey, island.bubbleShown, island.bubble.apart], [0, "", false, 0]);
        }

        function test_theWindowsTakeOverTogether() {
            media.active = true;
            wait(0);
            rest();
            timer.active = true;
            wait(0);
            island.stageDrawn(island.stages[0]);
            island.stageDrawn(island.stages[0]);
            tryVerify(() => island.pillReturning && island.bubbleReturning, 2500);
            compare(asked, ["pill", "bubble"]);
            island.pillDrawn();
            island.pillDrawn();
            island.bubbleDrawn();
            compare(island.front, 1, "the bubble has only been drawn once");
            compare(asked, ["pill", "bubble", "pill", "bubble"]);
            island.bubbleDrawn();
            compare([island.front, island.bubbleShown], [0, true]);
        }

        function test_nextToTheOpenView() {
            both();
            island.click();
            compare(island.goal, "media");
            rest();
            compare([island.view, island.bubbleKey, island.bubbleShown], ["media", "timer", true]);
            const stage = island.stages[island.front - 1];
            // The gap between them belongs to nobody.
            verify(stage.area.x + stage.area.width <= island.bubbleRect.x - Theme.bubbleGap);
            compare(stage.bubble, false);
            compare(island.bubbleRect.y, island.shape.top);
            // The other one opens, and they change places.
            const place = island.bubbleRect;
            island.clickBubble();
            rest();
            compare([island.view, island.bubbleKey, island.bubbleRect], ["timer", "media", place]);
            island.close();
            rest();
            compare([island.front, island.pillKey, island.bubbleKey, island.bubbleShown], [0, "media", "timer", true]);
        }

        function test_openedFromTheBubble() {
            both();
            island.clickBubble();
            rest();
            compare([island.view, island.bubbleKey, island.openedByUser], ["timer", "media", true]);
        }

        function test_theControlCenterHasNone() {
            both();
            island.showControlCenter();
            rest();
            compare([island.view, island.bubbleKey, island.bubbleShown], ["control", "", false]);
            island.close();
            rest();
            compare([island.pillKey, island.bubbleKey, island.bubbleShown], ["media", "timer", true]);
        }

        function test_aMessageLeavesItThere() {
            both();
            notice.active = true;
            island.present("notice");
            rest();
            compare([island.view, island.bubbleKey, island.bubbleShown], ["notice", "timer", true]);
            notice.active = false;
            island.leave("notice");
            rest();
            compare([island.pillKey, island.bubbleKey], ["media", "timer"]);
        }

        function test_theVolumeTakesThePill() {
            both();
            const before = island.bubbleRect.x;
            level.active = true;
            wait(0);
            rest();
            compare([island.pillKey, island.bubbleKey], ["level", "timer"]);
            verify(island.bubbleRect.x > before, "it makes room for a wider pill");
            compare(island.bubbleRect.x, island.pillRect.x + island.pillRect.width + Theme.bubbleGap);
            level.active = false;
            wait(0);
            rest();
            compare([island.pillKey, island.bubbleRect.x], ["media", before]);
        }

        function test_oneEndsWhileItIsOpen() {
            both();
            island.click();
            rest();
            timer.active = false;
            wait(0);
            rest();
            compare([island.view, island.bubbleKey, island.bubbleShown], ["media", "", false]);
            // And comes back.
            timer.active = true;
            wait(0);
            rest();
            compare([island.view, island.bubbleKey, island.bubbleShown], ["media", "timer", true]);
            // The one that is open ends.
            media.active = false;
            tryCompare(island, "goal", "timer", 500);
            rest();
            compare([island.view, island.bubbleKey, island.bubbleShown], ["timer", "", false]);
        }

        // Many things start and end while it is still moving.
        function test_neverAnEmptyBubble() {
            media.active = true;
            wait(0);
            for (let i = 0; i < 14; ++i) {
                timer.active = !timer.active;
                if (i % 3 === 1)
                    island.click();

                if (i % 5 === 2)
                    island.showControlCenter();

                for (let step = 0; step < i % 4; ++step) {
                    if (island.nextFront > 0)
                        island.stageDrawn(island.stages[island.nextFront - 1]);

                    wait(17);
                }
            }
            if (island.open)
                island.close();

            rest();
            compare([island.front, timer.active, island.bubbleKey, island.bubbleShown, island.bubble.apart], [0, false, "", false, 0]);
            timer.active = true;
            wait(0);
            rest();
            compare([island.bubbleKey, island.bubbleShown, island.bubble.apart], ["timer", true, 1]);
        }

        function test_turnedAround() {
            both();
            testActivities.swap();
            wait(0);
            rest();
            compare([island.pillKey, island.bubbleKey], ["timer", "media"]);
            testActivities.swap();
            wait(0);
            rest();
            compare([island.pillKey, island.bubbleKey], ["media", "timer"]);
        }

        // Until the two pictures are on their way. Returns the stage that shows it.
        function trading() {
            both();
            testActivities.swap();
            wait(0);
            const stage = island.stages[island.nextFront - 1];
            compare([island.trade.active, island.trade.moving, stage.bubble], [true, false, true]);
            // Nothing has changed until that window is there.
            compare([island.pillKey, island.bubbleKey, island.bubble.apart], ["media", "timer", 1]);
            island.stageDrawn(stage);
            island.stageDrawn(stage);
            compare([island.trade.moving, island.trade.toPill, island.trade.toBubble], [true, "timer", "media"]);
            tryVerify(() => island.trade.progress > 0.2, 1000);
            return stage;
        }

        function test_theyTradePlaces() {
            const stage = trading();
            let nearest = 1;
            let before = island.bubble.apart;
            while (island.trade.moving) {
                nearest = Math.min(nearest, island.bubble.apart);
                verify(Math.abs(island.bubble.apart - before) < 0.4, "from " + before + " to " + island.bubble.apart);
                before = island.bubble.apart;
                // All of it fits the window.
                const bubble = island.bubbleRectFor(island.currentRect(), island.bubble.apart);
                verify(bubble.x >= stage.area.x && bubble.x + bubble.width <= stage.area.x + stage.area.width);
                wait(8);
            }
            verify(nearest < 0.3, "the bubble has been inside: " + nearest);
            rest();
            compare([island.front, island.pillKey, island.bubbleKey, island.bubbleShown, island.bubble.apart], [0, "timer", "media", true, 1]);
        }

        // Then nothing but the pictures moves.
        function test_theyTradePlacesInAPillOfTheSameWidth() {
            timer.minimumWidth = 200;
            media.minimumWidth = 200;
            trading();
            rest();
            compare([island.pillWidth, island.pillKey, island.bubbleKey, island.bubble.apart], [200, "timer", "media", 1]);
            timer.minimumWidth = 0;
            media.minimumWidth = 0;
        }

        function test_turnedAroundTwice() {
            trading();
            testActivities.swap();
            wait(0);
            // First it finishes the one that it has begun.
            compare([island.trade.toPill, island.pillKey], ["timer", "timer"]);
            tryCompare(island.trade, "toPill", "media", 2000);
            compare(island.trade.moving, true);
            rest();
            compare([island.front, island.pillKey, island.bubbleKey, island.bubbleShown, island.bubble.apart], [0, "media", "timer", true, 1]);
        }

        function test_openedWhileTheyTradePlaces_data() {
            return [
                { "tag": "control center", "open": () => island.showControlCenter(), "view": "control", "bubble": "" },
                { "tag": "pill", "open": () => island.click(), "view": "timer", "bubble": "media" },
                { "tag": "message", "open": () => {
                    notice.active = true;
                    island.present("notice");
                }, "view": "notice", "bubble": "media" }
            ];
        }

        function test_openedWhileTheyTradePlaces(data) {
            trading();
            data.open();
            rest();
            compare([island.view, island.bubbleKey, island.bubbleShown, island.bubble.apart, island.trade.active], [data.view, data.bubble, data.bubble !== "", data.bubble !== "" ? 1 : 0, false]);
            notice.active = false;
            island.close();
            rest();
            compare([island.front, island.pillKey, island.bubbleKey, island.bubbleShown, island.bubble.apart], [0, "timer", "media", true, 1]);
        }

        function test_oneEndsWhileTheyTradePlaces_data() {
            return [{ "tag": "goes into the pill", "one": timer, "left": "media" }, { "tag": "goes into the bubble", "one": media, "left": "timer" }];
        }

        function test_oneEndsWhileTheyTradePlaces(data) {
            trading();
            data.one.active = false;
            wait(0);
            rest();
            compare([island.front, island.pillKey, island.bubbleKey, island.bubbleShown, island.bubble.apart], [0, data.left, "", false, 0]);
        }

        // It is over before the window has come.
        function test_notAfterAll() {
            both();
            testActivities.swap();
            wait(0);
            compare([island.trade.active, island.nextFront], [true, 1]);
            testActivities.swap();
            wait(0);
            rest();
            compare([island.front, island.pillKey, island.bubbleKey, island.bubbleShown, island.bubble.apart, island.trade.active], [0, "media", "timer", true, 1, false]);
        }

        function test_hiddenWhileTheyTradePlaces() {
            trading();
            island.vanish();
            compare([island.front, island.trade.active, island.bubble.apart], [0, false, 1]);
            wait(0);
            rest();
            compare([island.pillKey, island.bubbleKey, island.bubbleShown], ["timer", "media", true]);
        }

        // The next two begin as usual.
        function test_theTurnIsForgotten() {
            failOnWarning(/loop/);
            both();
            testActivities.swap();
            wait(0);
            rest();
            timer.active = false;
            wait(0);
            rest();
            compare(testActivities.swapped, "");
            timer.active = true;
            wait(0);
            rest();
            compare([island.pillKey, island.bubbleKey], ["media", "timer"]);
        }

        function test_pushedAway() {
            both();
            island.pushBubbleAway();
            wait(0);
            rest();
            compare([island.pillKey, island.bubbleKey], ["media", ""]);
            // It has something new.
            island.announce("timer");
            compare(testActivities.hiddenKey, "");
            island.close();
            wait(0);
            rest();
            compare([island.pillKey, island.bubbleKey], ["media", "timer"]);
        }

        function test_atTheEdges_data() {
            return [
                { "tag": "right edge", "x": 1, "y": 0, "side": "left" },
                { "tag": "left edge", "x": 0, "y": 0, "side": "right" },
                { "tag": "bottom", "x": 0.5, "y": 1, "side": "right" }
            ];
        }

        function test_atTheEdges(data) {
            at(data.x, data.y);
            both();
            compare([island.bubbleSide, island.bubbleShown], [data.side, true]);
            const inside = (rect) => rect.x >= 6 && rect.y >= 6 && rect.x + rect.width <= 1914 && rect.y + rect.height <= 1074;
            verify(inside(island.bubbleRect));
            island.click();
            rest();
            verify(inside(island.bubbleRect));
            const view = island.shape;
            verify(data.side === "left" ? island.bubbleRect.x + island.bubbleRect.width <= view.left : island.bubbleRect.x >= view.right);
            // At the edge that stays where it is.
            compare(data.y === 1 ? island.bubbleRect.y + island.bubbleRect.height : island.bubbleRect.y, data.y === 1 ? view.bottom : view.top);
        }

        function test_whileHidden() {
            both();
            island.blocked = true;
            island.vanish();
            timer.active = false;
            wait(0);
            compare([island.front, island.nextFront, island.bubbleKey], [0, 0, ""]);
            timer.active = true;
            wait(0);
            // Without a movement, since nobody sees it.
            compare([island.nextFront, island.bubbleKey, island.bubble.apart], [0, "timer", 1]);
        }

        function test_switchedOff() {
            testActivities.sharing = false;
            both();
            compare([island.pillKey, island.bubbleKey], ["timer", ""]);
            testActivities.sharing = true;
            wait(0);
            rest();
            compare([island.pillKey, island.bubbleKey], ["media", "timer"]);
        }
    }
}
