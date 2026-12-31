import QtQuick
import QtTest
import "../contents/ui"
import "../contents/ui/controlcenter"

// The presets in the tray of the edit mode.
Item {
    id: testRoot

    width: 440
    height: 200

    // Plasma normally provides these to every applet component.
    function i18n(text, ...values) {
        return values.reduce((result, value, i) => result.replace("%" + (i + 1), value), text);
    }

    function i18nc(context, text, ...values) {
        return i18n(text, ...values);
    }

    ControlLayout {
        id: layout

        onSaveRequested: (text) => savedText = text
        onPresetsSaveRequested: (text) => presetsText = text
    }

    QtObject {
        id: fakeApp

        readonly property var layout: layout
        readonly property QtObject island: QtObject {
            property bool menuOpen: false
        }
    }

    Component {
        id: listComponent

        PresetList {
            app: fakeApp
            width: 388
            height: 84
            onWanted: (index) => layout.usePreset(index)
        }
    }

    TestCase {
        name: "Presets"
        when: windowShown

        property var list: null

        function initTestCase() {
            failOnWarning(/TypeError|ReferenceError|Binding loop/);
        }

        function init() {
            layout.endEdit();
            layout.savedText = "";
            layout.presetsText = "";
            layout.beginEdit();
            list = createTemporaryObject(listComponent, testRoot);
            waitForRendering(list);
        }

        function all(item, matches, found = []) {
            for (let i = 0; i < item.children.length; ++i) {
                if (matches(item.children[i]))
                    found.push(item.children[i]);

                all(item.children[i], matches, found);
            }
            return found;
        }

        function cards() {
            return all(list, (item) => item instanceof PresetCard);
        }

        function add() {
            const button = all(list, (item) => item.Accessible.name === "Save as a preset")[0];
            verify(button);
            return button;
        }

        function test_choosing() {
            compare(cards().map((card) => card.chosen), [true, false, false]);
            mouseClick(cards()[1]);
            compare(cards().map((card) => card.chosen), [false, true, false]);
            cards()[2].forceActiveFocus();
            keyClick(Qt.Key_Return);
            compare(layout.chosenPreset, 2);
            // Once is enough: these tiles have a name.
            mouseClick(add());
            compare(cards().length, 3);
        }

        function test_savingWithAName() {
            layout.hide(layout.tiles[0].id);
            compare(cards().map((card) => card.chosen), [false, false, false]);
            mouseClick(add());
            tryVerify(() => cards().length === 4 && cards()[3].naming);
            const field = all(cards()[3], (item) => item instanceof TextInput)[0];
            tryVerify(() => field.activeFocus);
            compare(field.selectedText, "My layout");
            for (const letter of "Work")
                keyClick(letter);
            keyClick(Qt.Key_Return);
            compare([layout.presets[3].name, layout.naming], ["Work", -1]);
            // The keyboard stays on it, and Esc keeps the name.
            verify(cards()[3].activeFocus);
            keyClick(Qt.Key_F2);
            tryVerify(() => field.activeFocus);
            keyClick("x");
            keyClick(Qt.Key_Escape);
            compare(layout.presets[3].name, "Work");
            keyClick(Qt.Key_Delete);
            compare(layout.presets.length, 3);
        }

        // Those of the island can't be renamed or removed.
        function test_shippedOnesStay() {
            cards()[0].forceActiveFocus();
            keyClick(Qt.Key_F2);
            keyClick(Qt.Key_Delete);
            compare([layout.naming, layout.presets.length], [-1, 3]);
        }

        // A click beside the field keeps what has been typed.
        function test_clickBeside() {
            layout.hide(layout.tiles[0].id);
            mouseClick(add());
            tryVerify(() => cards().length === 4 && cards()[3].naming);
            const field = all(cards()[3], (item) => item instanceof TextInput)[0];
            tryVerify(() => field.activeFocus);
            keyClick("A");
            cards()[3].forceActiveFocus();
            compare([layout.presets[3].name.toLowerCase(), layout.naming], ["a", -1]);
        }
    }
}
