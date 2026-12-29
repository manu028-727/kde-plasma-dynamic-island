import QtQuick
import QtTest
import "../contents/ui/island"

Item {
    Component {
        id: beatComponent

        Beat {
            property var steps: []

            onStep: (ms) => steps = steps.concat(ms)
        }
    }

    TestCase {
        name: "Beat"
        when: windowShown

        // Whatever Qt's own timer does in the meantime.
        function test_oneStepForEachFrame() {
            const beat = createTemporaryObject(beatComponent, parent);
            beat.frame();
            compare(beat.steps.length, 0, "nothing moves");
            beat.running = true;
            for (let i = 1; i <= 12; ++i) {
                wait(i % 3 === 0 ? 24 : 12);
                beat.frame();
                compare(beat.steps.length, i);
            }
            // Frames that come a little early or late don't make the steps uneven.
            beat.steps.slice(1).forEach((ms, i) => verify(Math.abs(ms - beat.steps[i]) < 3, beat.steps[i] + " then " + ms));
            beat.running = false;
            beat.frame();
            compare(beat.steps.length, 12);
        }

        // At rest, frames come whenever there is something to draw.
        function test_learnsOnlyFromMovements() {
            const beat = createTemporaryObject(beatComponent, parent);
            for (let i = 0; i < 6; ++i) {
                wait(45);
                beat.frame();
            }
            beat.running = true;
            wait(45);
            beat.frame();
            compare(beat.pace, 16.7);
        }

        function test_aSlowComputer() {
            const beat = createTemporaryObject(beatComponent, parent);
            // One late frame changes nothing.
            [17, 16, 60, 17, 17].forEach((ms) => beat.learn(ms));
            verify(Math.abs(beat.pace - 16.7) < 1, beat.pace);
            // But it must not take four times as long if all of them are late.
            [66, 66, 66, 66, 66].forEach((ms) => beat.learn(ms));
            verify(beat.pace > 50, beat.pace);
            // A fast screen, or a pause between two movements.
            beat.learn(1300);
            verify(beat.pace > 50);
            for (let i = 0; i < 40; ++i)
                beat.learn(7);
            verify(Math.abs(beat.pace - 7) < 0.5, beat.pace);
        }

        // Its screen is off, for example.
        function test_goesOnWithoutFrames() {
            const beat = createTemporaryObject(beatComponent, parent);
            beat.running = true;
            wait(60);
            compare(beat.steps.length, 0);
            tryVerify(() => beat.steps.length > 5, 1000);
        }
    }
}
