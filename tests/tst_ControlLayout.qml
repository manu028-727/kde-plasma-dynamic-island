import QtQuick
import QtTest
import "../contents/ui/controlcenter"
import "../contents/ui/controlcenter/ModuleRegistry.js" as ModuleRegistry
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
            layout.endEdit();
            layout.forget();
            layout.titled = false;
            layout.presetsText = "";
            layout.savedText = JSON.stringify([{ "id": "userPower", "w": 8, "h": 3, "col": 0, "row": 0, "v": 2 }, { "id": "volume", "w": 8, "h": 1, "col": 0, "row": 3, "v": 2 }]);
        }

        function saved() {
            return JSON.parse(layout.savedText).map((tile) => tile.id);
        }

        // Exactly as much as the page needs, or it would scroll by a few pixels.
        function test_height() {
            const tiles = 4 * 44 + 3 * 8;
            compare([layout.cell, layout.tilesHeight], [44, tiles]);
            compare(layout.pageHeight, 16 + tiles + 8 + Theme.buttonHeight + 16);
            layout.titled = true;
            compare(layout.pageHeight, 56 + tiles + 16);
            // The bar comes on top of that, where there was no button.
            for (const id of ["notifications", "kdeConnect"])
                layout.add(id);
            const whole = layout.pageHeight;
            layout.beginEdit();
            compare(layout.pageHeight, whole + 8 + Theme.buttonHeight);
        }

        // It grows for what is new, but never gets lower under the pointer.
        function test_heightWhileEdited() {
            layout.beginEdit();
            // Room for the page with the other tiles.
            compare(layout.pageHeight, 420);
            layout.add("notifications");
            layout.add("kdeConnect");
            const high = layout.pageHeight;
            verify(high > 700, high);
            compare(high, layout.wholeHeight);
            layout.hide("notifications");
            layout.hide("kdeConnect");
            compare(layout.pageHeight, high);
            layout.endEdit();
            verify(layout.pageHeight < 420, layout.pageHeight);
            layout.beginEdit();
            compare(layout.pageHeight, 420);
        }

        // Nothing has to be saved, so nothing can get lost.
        function test_everyChangeIsSaved() {
            layout.beginEdit();
            layout.add("theme");
            compare(saved(), ["userPower", "volume", "theme"]);
            layout.hide("volume");
            compare(saved(), ["userPower", "theme"]);
            layout.setSize("theme", 4, 1);
            // As if the island had closed.
            layout.endEdit();
            compare(layout.tiles.map((tile) => [tile.id, tile.w, tile.h, tile.row]), [["userPower", 8, 3, 0], ["theme", 4, 1, 3]]);
        }

        function test_undo() {
            const before = layout.savedText;
            compare(layout.undoable, false);
            layout.beginEdit();
            layout.hide("volume");
            layout.add("theme");
            layout.moveBy("theme", 1, 0);
            layout.usePreset(1);
            // What changes nothing is no step.
            layout.usePreset(1);
            layout.setSize("theme", 1, 1);
            compare(layout.history.length, 4);
            for (let i = 0; i < 4; ++i)
                layout.undo();
            compare([layout.undoable, layout.savedText], [false, before]);
            layout.undo();
            compare(layout.savedText, before);
            // Also after the edit mode, until the island closes.
            layout.hide("volume");
            layout.endEdit();
            layout.undo();
            compare(layout.savedText, before);
            layout.hide("volume");
            layout.forget();
            compare(layout.undoable, false);
        }

        function test_theLastOneStays() {
            layout.hide("volume");
            layout.hide("userPower");
            compare(layout.tiles.map((tile) => tile.id), ["userPower"]);
        }

        // One thing after the other.
        function test_goingBack() {
            layout.beginEdit();
            layout.panel = "add";
            layout.goBack();
            compare([layout.panel, layout.editing], ["", true]);
            layout.chosenId = "volume";
            layout.goBack();
            compare([layout.chosenId, layout.editing], ["", true]);
            layout.goBack();
            compare([layout.editing, layout.focusesButton], [false, false]);
            layout.beginEdit("userPower");
            layout.goBack();
            compare([layout.editing, layout.focusesButton], [false, true]);
            layout.beginResizing("volume");
            compare([layout.editing, layout.chosenId], [true, "volume"]);
            layout.hide("volume");
            compare(layout.chosenId, "");
        }

        // Each has a name, a word on what it does, a group, and sizes that it can have.
        function test_everyTileIsDescribed() {
            const groups = layout.groups.map((group) => group.id);
            for (const module of layout.modules) {
                verify(layout.names[module.id] && layout.descriptions[module.id], module.id);
                verify(groups.includes(module.group), module.id);
                layout.savedText = JSON.stringify([{ "id": module.id, "w": 2, "h": 2, "col": 0, "row": 0, "v": 2 }]);
                for (const [w, h] of ModuleRegistry.sizesOf(module.id)) {
                    layout.setSize(module.id, w, h);
                    compare([layout.tiles[0].w, layout.tiles[0].h], [w, h], module.id);
                }
            }
        }

        // Or a better one in a later version would never be seen.
        function test_theDefaultIsNotSaved() {
            layout.beginEdit();
            layout.usePreset(0);
            compare(layout.savedText, "");
            compare(layout.tiles.length, 12);
            layout.hide("userPower");
            compare(saved().length, 11);
            layout.undo();
            compare(layout.savedText, "");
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
            layout.endEdit();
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
            layout.hide("userPower");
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
            // They don't change with the tiles.
            layout.undo();
            layout.endEdit();
            compare(names().slice(3), ["essentials 2"]);
        }

        // Nothing is in the list that nobody has put there.
        function test_onlyWhatHasBeenSaved() {
            layout.beginEdit();
            layout.usePreset(1);
            layout.endEdit();
            compare([names().length, layout.presetsText], [3, ""]);
            layout.beginEdit();
            layout.usePreset(0);
            layout.hide("media");
            layout.usePreset(2);
            layout.undo();
            layout.endEdit();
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
