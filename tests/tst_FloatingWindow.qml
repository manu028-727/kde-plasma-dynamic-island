import QtQuick
import QtTest
import "../contents/ui/windows"

// A window that somebody else closes: with a shortcut, or because its screen is gone.
TestCase {
    id: test

    name: "FloatingWindow"
    when: windowShown

    Component {
        id: floating

        FloatingWindow {
            property int times: 0
            property bool letGo: false

            onDismissed: {
                times++;
                if (letGo)
                    wanted = false;

            }

            mainItem: Item {
                width: 100
                height: 40
            }
        }
    }

    function open(properties) {
        const made = createTemporaryObject(floating, test, properties);
        verify(made);
        return made;
    }

    function test_opensWhenWanted() {
        const made = open({
            "wanted": false
        });
        verify(!made.visible);
        made.wanted = true;
        verify(made.visible);
        made.wanted = false;
        verify(!made.visible);
        compare(made.times, 0);
    }

    function test_comesBack() {
        const made = open({});
        verify(made.visible);
        made.close();
        compare(made.times, 1);
        verify(!made.visible);
        tryVerify(() => made.visible);
        compare(made.times, 1);
    }

    function test_staysAwayIfNobodyWantsIt() {
        const made = open({
            "letGo": true
        });
        made.close();
        compare(made.times, 1);
        wait(150);
        verify(!made.visible);
        // And it can be opened again.
        made.wanted = true;
        verify(made.visible);
    }

    function test_reopens() {
        const made = open({});
        made.reopen();
        verify(!made.visible);
        tryVerify(() => made.visible);
        compare(made.times, 0);
    }
}
