import QtQuick
import QtTest
import "../contents/ui/system"

// Needs plasma5support, as the island does for everything it gets from a command.
Item {
    Component {
        id: commandsComponent

        Commands {
            property var early: []

            // Before the part that runs them is there.
            Component.onCompleted: run("echo early", (text) => early.push(text.trim()))
        }
    }

    TestCase {
        name: "Commands"

        function test_answers() {
            const commands = createTemporaryObject(commandsComponent, this);
            const answers = [];
            commands.run("echo one", (text) => answers.push(text.trim()));
            // Two who ask for the same get the same.
            commands.run("echo one", (text) => answers.push(text.trim() + "!"));
            tryCompare(answers, "length", 2);
            compare(answers.join(), "one,one!");
            tryCompare(commands.early, "length", 1);
            compare(commands.early[0], "early");
        }

        function test_againFromTheAnswer() {
            const commands = createTemporaryObject(commandsComponent, this);
            let count = 0;
            const again = () => {
                if (++count < 3)
                    commands.run("echo again", again);

            };
            commands.run("echo again", again);
            tryVerify(() => count === 3);
            commands.run("true");
            wait(100);
            compare(Object.keys(commands.waiting).length, 0);
        }
    }
}
