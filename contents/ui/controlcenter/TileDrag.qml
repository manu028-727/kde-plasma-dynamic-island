import QtQuick
import "../theme"
import "Arrange.js" as Arrange
import "LayoutMath.js" as LayoutMath
import "ModuleRegistry.js" as ModuleRegistry

// Moving and resizing tiles in the control center's edit mode. The tile itself follows the
// pointer, and the others make room at once. Until it is let go, only that is seen, and the layout
// stays as it is. All positions are in pixels of the grid.
QtObject {
    id: tileDrag

    required property ControlLayout layout
    // Set by the page while it exists.
    property var page: null
    readonly property real pitch: layout.cell + layout.gap
    readonly property bool busy: heldId !== "" || resizedId !== ""

    // ---- Moving ----

    // The tile that is held, also one that isn't in the grid yet.
    property string heldId: ""
    // Where the pointer has it, and where the pointer is.
    property real grabX: 0
    property real grabY: 0
    property real pointerX: 0
    property real pointerY: 0
    readonly property var held: layout.tiles.find((tile) => tile.id === heldId) ?? (heldId === "" ? null : ModuleRegistry.defaultSize(heldId))
    readonly property real heldWidth: held ? held.w * pitch - layout.gap : 0
    readonly property real heldHeight: held ? held.h * pitch - layout.gap : 0
    readonly property real heldX: Math.max(-4, Math.min(layout.gridWidth - heldWidth + 4, pointerX - grabX))
    readonly property real heldY: Math.max(-4, pointerY - grabY)
    // A large one gets smaller in the hand, or one couldn't see where it goes.
    readonly property real heldScale: {
        const small = Math.sqrt(Theme.px(200) * Theme.px(120) / Math.max(1, heldWidth * heldHeight));
        return small < 0.95 ? Math.max(0.5, small) : 1 + Math.min(0.04, Theme.px(6) / Math.max(1, heldWidth));
    }
    // -1 while it goes up, 1 while it goes down. It has to come back a little to turn around.
    property int way: 0
    property real furthest: 0

    function lookWhereItGoes(y) {
        const back = 0.5;
        if (way === 0 && Math.abs(y - furthest) > 0.2 || way < 0 && y > furthest + back || way > 0 && y < furthest - back)
            way = y > furthest ? 1 : -1;
        else if (way === 0 || way < 0 && y > furthest || way > 0 && y < furthest)
            return ;

        furthest = y;
    }
    // Where it would go now, see Arrange.js.
    property var place: null

    function pickUp(id, x, y, atX, atY) {
        if (!layout.editing || busy)
            return ;

        layout.chosenId = "";
        grabX = atX;
        grabY = atY;
        pointerX = x;
        pointerY = y;
        place = null;
        next = null;
        way = 0;
        heldId = id;
        furthest = heldY / pitch;
        find();
    }

    function carry(x, y) {
        if (heldId === "")
            return ;

        pointerX = x;
        pointerY = y;
        find();
    }

    // Not with every pixel: it is a lot to work out.
    property real foundX: -1
    property real foundY: -1
    // Where it would go, while the others still wait. Whoever passes by quickly doesn't stir them.
    property var next: null
    readonly property Timer patience: Timer {
        interval: 90
        onTriggered: tileDrag.take()
    }

    function find() {
        const x = heldX / pitch;
        const y = heldY / pitch;
        if (next && Math.abs(x - foundX) < 0.08 && Math.abs(y - foundY) < 0.08)
            return ;

        foundX = x;
        foundY = y;
        lookWhereItGoes(y);
        const before = next;
        next = Arrange.drop(layout.tiles, held, x, y, before, way);
        if (!place)
            take();
        else if (!LayoutMath.samePlaces(next.tiles, before.tiles))
            patience.restart();

    }

    function take() {
        patience.stop();
        // The same as before isn't news for the tiles.
        if (next && (!place || !LayoutMath.samePlaces(next.tiles, place.tiles)))
            place = next;

    }

    function letGo() {
        take();
        // In this order, or the old layout would be back for a moment.
        if (heldId !== "" && place)
            layout.change(place.tiles, heldId);

        reset();
    }

    // ---- Resizing ----

    property string resizedId: ""
    // Which edges are held.
    property bool atLeft: false
    property bool atRight: false
    property bool atBottom: false
    property real startX: 0
    property real startY: 0
    // In cells: as it was, and as it would be now.
    property var before: ({ "col": 0, "row": 0, "w": 1, "h": 1 })
    property int wantedW: 1
    property int wantedH: 1
    // As the pointer has it, between two sizes.
    property real liveX: 0
    property real liveWidth: 0
    property real liveHeight: 0
    property var resized: []

    function beginResize(id, x, y, edges) {
        const tile = layout.tiles.find((one) => one.id === id);
        if (!layout.editing || busy || !tile)
            return ;

        before = tile;
        atLeft = edges.left ?? false;
        atRight = edges.right ?? false;
        atBottom = edges.bottom ?? false;
        startX = x;
        startY = y;
        wantedW = tile.w;
        wantedH = tile.h;
        resized = layout.tiles;
        pointerX = x;
        pointerY = y;
        stretch(x, y);
        resizedId = id;
    }

    function pixels(cells) {
        return cells * pitch - layout.gap;
    }

    function stretch(x, y) {
        const smallest = ModuleRegistry.minSize(before.id);
        const largest = ModuleRegistry.maxSize(before.id);
        const mostW = Math.min(largest.w, atLeft ? before.col + before.w : LayoutMath.COLUMNS);
        const width = pixels(before.w) + (atRight ? x - startX : atLeft ? startX - x : 0);
        const height = pixels(before.h) + (atBottom ? y - startY : 0);
        liveWidth = Math.max(pixels(smallest.w), Math.min(pixels(mostW), width));
        liveHeight = Math.max(pixels(smallest.h), Math.min(pixels(Math.min(largest.h, LayoutMath.MAX_HEIGHT)), height));
        // It is held by the other edge. In the last columns, there is only room to the left.
        const left = before.col * pitch;
        liveX = atLeft ? left + pixels(before.w) - liveWidth : Math.min(left, layout.gridWidth - liveWidth);
        const w = Math.max(1, Math.round((liveWidth + layout.gap) / pitch));
        const h = Math.max(1, Math.round((liveHeight + layout.gap) / pitch));
        if (w === wantedW && h === wantedH)
            return ;

        wantedW = w;
        wantedH = h;
        resized = Arrange.resize(layout.tiles, before.id, Object.assign({
            "w": w,
            "h": h
        }, atLeft ? {
            "col": before.col + before.w - w
        } : {}));
    }

    function pull(x, y) {
        if (resizedId === "")
            return ;

        pointerX = x;
        pointerY = y;
        stretch(x, y);
    }

    function endResize() {
        if (resizedId !== "")
            layout.change(resized, resizedId);

        reset();
    }

    // ---- Both ----

    // The layout as it would be if it was let go now.
    readonly property var previewTiles: resizedId !== "" ? resized : heldId !== "" && place ? place.tiles : layout.tiles

    // The names first: from then on the tile goes to its place, from where it is.
    function reset() {
        patience.stop();
        heldId = "";
        resizedId = "";
        place = null;
        next = null;
        foundX = -1;
        foundY = -1;
    }
}
