import QtQuick
import "LayoutMath.js" as LayoutMath
import "ModuleRegistry.js" as ModuleRegistry

// Dragging and resizing tiles in the control center's edit mode. Until the mouse is let go,
// only the preview changes, not the layout.
QtObject {
    id: tileDrag

    required property ControlLayout layout
    // Both are set by the page while it exists. Positions are in the host's coordinates, which
    // cover the whole window.
    property Item host: null
    property var page: null

    // The card or palette entry being dragged.
    property bool active: false
    property var source: null
    property real x: 0
    property real y: 0
    property int size: 54
    // Which of the tile's own cells was grabbed.
    property int grabCol: 0
    property int grabRow: 0

    // Where it would go: a cell, back to the palette, or nowhere.
    property int dropCol: -1
    property int dropRow: -1
    property bool overPalette: false
    property bool dropRefused: false
    readonly property bool hasDropCell: dropCol >= 0 && dropRow >= 0

    property bool resizing: false
    property int resizeIndex: -1
    property int resizeWidth: 1
    property int resizeHeight: 1

    readonly property bool busy: active || resizing
    readonly property var draggedSize: source ? source.fromPalette ? ModuleRegistry.defaultSize(source.moduleId) : { "w": source.moduleWidthUnits, "h": source.moduleHeightUnits } : { "w": 1, "h": 1 }

    // The layout as it would be if the mouse was let go now.
    readonly property var previewTiles: {
        if (resizing)
            return LayoutMath.resize(layout.tiles, resizeIndex, resizeWidth, resizeHeight);
        if (!active || !source || !hasDropCell || source.fromPalette && LayoutMath.contains(layout.tiles, source.moduleId))
            return layout.tiles;

        const gap = Object.assign({}, draggedSize, { "id": LayoutMath.PLACEHOLDER });
        return LayoutMath.insertAt(source.fromPalette ? layout.tiles : LayoutMath.without(layout.tiles, source.moduleIndex), gap, dropCol, dropRow);
    }

    function begin(item, handle, mouse, ghostSize, cellCol, cellRow) {
        if (!layout.editing || !host)
            return ;

        source = item;
        size = ghostSize;
        grabCol = cellCol;
        grabRow = cellRow;
        const point = handle.mapToItem(host, mouse.x, mouse.y);
        x = point.x;
        y = point.y;
        active = true;
    }

    function move(handle, mouse) {
        if (!active || !host)
            return ;

        const point = handle.mapToItem(host, mouse.x, mouse.y);
        x = point.x;
        y = point.y;
        findDrop();
    }

    function findDrop() {
        const target = page ? page.dropTargetAt(x, y) : null;
        overPalette = target?.palette ?? false;
        dropCol = target?.col ?? -1;
        dropRow = target?.row ?? -1;
        dropRefused = target?.refused ?? false;
    }

    function drop(handle, mouse) {
        move(handle, mouse);
        if (active && source) {
            if (overPalette && !source.fromPalette)
                layout.remove(source.moduleIndex);
            else if (hasDropCell)
                commitDrop();
            else if (dropRefused && source.fromPalette)
                layout.add(source.moduleId);
        }
        reset();
    }

    function commitDrop() {
        layout.focusedId = "";
        if (source.fromPalette) {
            if (!LayoutMath.contains(layout.tiles, source.moduleId))
                layout.setDraft(LayoutMath.insertAt(layout.tiles, draggedSize, dropCol, dropRow));

        } else {
            layout.setDraft(LayoutMath.insertAt(LayoutMath.without(layout.tiles, source.moduleIndex), layout.tiles[source.moduleIndex], dropCol, dropRow));
        }
    }

    function beginResize(card) {
        if (!layout.editing || card.moduleIndex < 0)
            return ;

        resizeIndex = card.moduleIndex;
        resizeWidth = card.moduleWidthUnits;
        resizeHeight = card.moduleHeightUnits;
        resizing = true;
    }

    function resize(w, h) {
        if (!resizing)
            return ;

        const size = LayoutMath.clampSize(layout.tiles[resizeIndex].id, w, h);
        resizeWidth = size.w;
        resizeHeight = size.h;
    }

    function endResize() {
        if (resizing) {
            layout.focusedId = "";
            layout.setDraft(previewTiles);
        }

        reset();
    }

    function reset() {
        active = false;
        resizing = false;
        source = null;
        resizeIndex = -1;
        dropCol = -1;
        dropRow = -1;
        overPalette = false;
        dropRefused = false;
    }
}
