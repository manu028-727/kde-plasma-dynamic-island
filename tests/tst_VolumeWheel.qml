import QtQuick
import QtTest
import "../contents/ui/pill" as Pill

TestCase {
    id: testCase

    name: "VolumeWheel"

    property var steps: []

    Pill.VolumeWheel {
        id: volumeWheel

        onStep: (up, small) => testCase.steps.push((up ? "+" : "-") + (small ? "1" : "5"))
    }

    function init() {
        steps = [];
        volumeWheel.rest = 0;
        volumeWheel.waiting = 0;
    }

    function turn(y, x) {
        volumeWheel.scroll({
            "angleDelta": Qt.point(x ?? 0, y),
            "phase": Qt.NoScrollPhase
        });
    }

    function slide(y, x, phase) {
        volumeWheel.scroll({
            "angleDelta": Qt.point(x ?? 0, y),
            "phase": phase ?? Qt.ScrollUpdate
        });
    }

    function test_everyNotchOfAWheelIsAStep() {
        turn(120);
        turn(120);
        turn(-120);
        compare(steps, ["+5", "+5", "-5"]);
    }

    function test_aFineWheelNeedsAWholeNotch() {
        for (let i = 0; i < 7; ++i)
            turn(15);
        compare(steps, []);
        turn(15);
        compare(steps, ["+5"]);
    }

    function test_aTouchpadCountsTheDistance() {
        // 25 tiny movements of 4 pixels each.
        for (let i = 0; i < 25; ++i)
            slide(48);
        tryCompare(volumeWheel, "waiting", 0);
        compare(steps.length, 10);
        verify(steps.every((step) => step === "+1"));
    }

    function test_turningBackOnATouchpad() {
        slide(600);
        slide(-840);
        tryCompare(volumeWheel, "waiting", 0);
        compare(steps.filter((step) => step === "-1").length - steps.filter((step) => step === "+1").length, 2);
    }

    function test_theBeginningAndTheEndDoNothing() {
        slide(0, 0, Qt.ScrollBegin);
        slide(0, 0, Qt.ScrollEnd);
        compare(volumeWheel.waiting, 0);
        compare(steps, []);
    }

    function test_sidewaysDoesNothing() {
        for (let i = 0; i < 40; ++i)
            slide(24, 60);
        turn(0, 120);
        compare(volumeWheel.waiting, 0);
        compare(steps, []);
    }
}
