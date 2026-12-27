import QtQuick
import "LayoutMath.js" as LayoutMath
import "ModuleRegistry.js" as ModuleRegistry

// The tiles of the control center: the saved ones, or a draft of them while they are edited.
QtObject {
    id: layout

    property string savedText: ""
    readonly property var saved: LayoutMath.parse(savedText)
    property var draft: []
    property bool editing: false

    readonly property var tiles: editing ? draft : saved
    readonly property bool changed: editing && !LayoutMath.same(draft, saved)
    readonly property var modules: ModuleRegistry.allModules()

    signal saveRequested(string text)

    function beginEdit() {
        draft = saved;
        editing = true;
    }

    function saveEdit() {
        if (changed)
            saveRequested(JSON.stringify(draft));

        editing = false;
    }

    function cancelEdit() {
        editing = false;
    }

    function resetToDefault() {
        draft = ModuleRegistry.defaultLayout();
    }

    function setDraft(tiles) {
        if (editing)
            draft = LayoutMath.sanitize(LayoutMath.settle(tiles));

    }

    // At the first free cell.
    function add(id) {
        if (!LayoutMath.contains(tiles, id))
            setDraft(tiles.concat([ModuleRegistry.defaultSize(id)]));

    }

    function remove(index) {
        setDraft(LayoutMath.without(tiles, index));
    }
}
