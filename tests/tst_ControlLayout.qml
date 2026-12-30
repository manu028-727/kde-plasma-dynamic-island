import QtQuick
import QtTest
import "../contents/ui/controlcenter"
import "../contents/ui/theme"

Item {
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

    TestCase {
        name: "ControlLayout"

        function init() {
            layout.cancelEdit();
            layout.titled = false;
            layout.presetsText = "";
            layout.savedText = JSON.stringify([{ "id": "userPower", "w": 8, "h": 3, "col": 0, "row": 0, "v": 2 }, { "id": "volume", "w": 8, "h": 1, "col": 0, "row": 3, "v": 2 }]);
        }

        // Exactly as much as the page needs, or it would scroll by a few pixels.
        function test_height() {
            const tiles = 4 * 44 + 3 * 8;
            compare([layout.cell, layout.tilesHeight], [44, tiles]);
            compare(layout.pageHeight, 16 + tiles + 8 + Theme.buttonHeight + 16);
            layout.titled = true;
            compare(layout.pageHeight, 56 + tiles + 16);
        }

        // It would change under the pointer.
        function test_keepsItsSizeWhileEdited() {
            const before = layout.pageHeight;
            layout.beginEdit();
            // Room for the tray with the hidden ones.
            compare(layout.pageHeight, 560);
            layout.add("notifications");
            layout.add("kdeConnect");
            layout.add("media");
            compare(layout.pageHeight, 560);
            layout.saveEdit();
            verify(layout.pageHeight > 560, layout.pageHeight);
            layout.beginEdit();
            const high = layout.pageHeight;
            layout.remove(0);
            layout.remove(0);
            compare(layout.pageHeight, high);
            layout.cancelEdit();
            compare(layout.pageHeight, high);
            verify(high > before);
        }

        // Or a better one in a later version would never be seen.
        function test_theDefaultIsNotSaved() {
            layout.beginEdit();
            layout.resetToDefault();
            layout.saveEdit();
            compare(layout.savedText, "");
            compare(layout.tiles.length, 12);
            layout.beginEdit();
            layout.remove(0);
            layout.saveEdit();
            compare(JSON.parse(layout.savedText).length, 11);
        }

        function names() {
            return layout.presets.map((preset) => preset.name);
        }

        // Three come with the island. Each can be used, and none is higher than 80 % of a small screen.
        function test_shippedPresets() {
            compare(names(), ["Essentials", "Quick buttons", "Devices"]);
            layout.beginEdit();
            for (let i = 0; i < 3; ++i) {
                layout.usePreset(i);
                compare([layout.chosenPreset, layout.isPreset], [i, true]);
            }
            layout.saveEdit();
            compare(layout.chosenPreset, 2);
            verify(layout.pageHeight <= 0.8 * 1080 && layout.pageHeight < 760, layout.pageHeight);
        }

        function test_ownPresets() {
            layout.beginEdit();
            compare([layout.chosenPreset, layout.isPreset], [-1, false]);
            layout.addPreset();
            // Its name is ready to be changed.
            compare([names()[3], layout.naming, layout.chosenPreset], ["My layout", 0, 3]);
            layout.renamePreset(0, "  Evening  with\tmusic ");
            compare(names()[3], "Evening with music");
            layout.remove(0);
            layout.addPreset();
            compare(names().slice(3), ["Evening with music", "My layout"]);
            // No two have the same name, and an empty one is no name.
            layout.renamePreset(1, "essentials");
            compare(names()[4], "essentials 2");
            layout.renamePreset(1, "   ");
            compare(names()[4], "essentials 2");
            layout.add("theme");
            layout.replacePreset(0);
            compare(layout.presets[3].tiles.map((tile) => tile.id), ["volume", "theme"]);
            layout.removePreset(0);
            compare(names().slice(3), ["essentials 2"]);
            // They are kept, also if the tiles are not.
            layout.cancelEdit();
            compare(names().slice(3), ["essentials 2"]);
        }

        // Nothing is in the list that nobody has put there.
        function test_onlyWhatHasBeenSaved() {
            layout.beginEdit();
            layout.usePreset(1);
            layout.saveEdit();
            compare([names().length, layout.presetsText], [3, ""]);
            layout.beginEdit();
            layout.usePreset(0);
            layout.remove(2);
            layout.saveEdit();
            layout.beginEdit();
            layout.usePreset(2);
            layout.saveEdit();
            compare([names().length, layout.presetsText], [3, ""]);
        }

        function test_sizes() {
            for (const size of [0.75, 1.25, 1.5]) {
                Theme.size = size;
                compare(layout.tilesHeight, 4 * layout.cell + 3 * Theme.gap);
                // The tiles fill the width, but for what is lost to whole pixels.
                const width = 8 * layout.cell + 7 * Theme.gap + 2 * Theme.padding;
                verify(width <= layout.pageWidth && width > layout.pageWidth - 8, size);
            }
            Theme.size = 1;
        }
    }
}
