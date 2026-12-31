.pragma library
.import "ModuleRegistry.js" as ModuleRegistry

// Where the control center's tiles go. A layout is a list of { id, w, h, col, row, v }, in
// cells of a grid that is COLUMNS wide. It is saved as JSON; "v": 2 marks today's cell size,
// anything older used cells twice as large. Nothing here changes the layout it is given.

const COLUMNS = 8;
const MAX_HEIGHT = 6;
const MAX_ROWS = 64;

function number(value, fallback) {
    const result = Number(value);
    return isFinite(result) ? result : fallback;
}

function clampInt(value, minimum, maximum) {
    return Math.max(minimum, Math.min(maximum, Math.round(number(value, minimum))));
}

function hasCell(item) {
    return isFinite(Number(item.col)) && isFinite(Number(item.row));
}

function widthOf(item) {
    return clampInt(item ? item.w : 1, 1, COLUMNS);
}

function heightOf(item) {
    return clampInt(item ? item.h : 1, 1, MAX_HEIGHT);
}

function clampSize(id, w, h) {
    const smallest = ModuleRegistry.minSize(id);
    const largest = ModuleRegistry.maxSize(id);
    return { "w": clampInt(w, smallest.w, largest.w), "h": clampInt(h, smallest.h, largest.h) };
}

function clone(layout) {
    return (layout || []).map(function(item) {
        return Object.assign({}, item);
    });
}

// Reads what an earlier version, or a person, may have written. asTheyWere: with the names that
// tiles had in earlier versions.
function repair(layout, asTheyWere) {
    const out = [];
    const seen = {};
    // The one that is there already keeps its place.
    const present = layout.map(function(item) {
        return item ? item.id : "";
    });
    for (let i = 0; i < layout.length; ++i) {
        const item = layout[i] || {};
        const successor = ModuleRegistry.successorOf(item.id);
        const id = asTheyWere || successor === "" ? item.id : successor;
        const known = ModuleRegistry.has(id) || asTheyWere && successor !== "";
        if (!known || seen[id] || id !== item.id && present.includes(id))
            continue;

        const scale = item.v === 2 ? 1 : 2;
        const size = clampSize(id, number(item.w, 1) * scale, number(item.h, 1) * scale);
        const tile = { "id": id, "w": size.w, "h": size.h, "v": 2 };
        if (hasCell(item)) {
            tile.col = clampInt(item.col, 0, COLUMNS - size.w);
            tile.row = clampInt(item.row, 0, MAX_ROWS - size.h);
        }
        seen[id] = true;
        out.push(tile);
    }
    return out;
}

function sanitize(layout) {
    const tiles = repair(layout, false);
    return tiles.length > 0 ? tiles : ModuleRegistry.defaultLayout();
}

// Takes out the rows that no tile is in.
function closeRows(tiles) {
    const used = [];
    let rows = 0;
    tiles.forEach(function(tile) {
        rows = Math.max(rows, tile.row + tile.h);
        for (let row = tile.row; row < tile.row + tile.h; ++row)
            used[row] = true;
    });
    const above = [0];
    for (let row = 0; row < rows; ++row)
        above.push(above[row] + (used[row] ? 0 : 1));
    return tiles.map(function(tile) {
        return Object.assign({}, tile, { "row": tile.row - above[tile.row] });
    });
}

// A saved layout as it is used now. Where two tiles have become one, the place of the other one is
// free, and a row that is empty then closes. Apart from that, everything stays where it was.
function modern(layout) {
    const tiles = settle(sanitize(layout));
    const gone = layout.some(function(item) {
        return item && ModuleRegistry.successorOf(item.id) !== "";
    });
    return gone ? closeRows(tiles) : tiles;
}

function parse(text) {
    let layout = null;
    try {
        layout = JSON.parse(text || "[]");
    } catch (e) {
        console.warn("Dynamic Island: ignoring a damaged control center layout:", e);
    }
    if (!Array.isArray(layout) || layout.length === 0 || ModuleRegistry.isDefault(repair(layout, true)))
        return ModuleRegistry.defaultLayout();

    // Whatever has a place keeps it, also if it isn't the one that was saved.
    const tiles = layout.some(function(item) {
        return item && ModuleRegistry.successorOf(item.id) !== "";
    }) ? modern(layout) : sanitize(layout);
    return ModuleRegistry.isDefault(tiles) ? ModuleRegistry.defaultLayout() : tiles;
}

function same(left, right) {
    return JSON.stringify(sanitize(left || [])) === JSON.stringify(sanitize(right || []));
}

// Whether every tile is where it was, and as large.
function samePlaces(left, right) {
    return left.length === right.length && left.every(function(tile, i) {
        const other = right[i];
        return tile.id === other.id && tile.col === other.col && tile.row === other.row && tile.w === other.w && tile.h === other.h;
    });
}

function contains(layout, id) {
    return layout.some(function(item) {
        return item && item.id === id;
    });
}

function cellIndex(col, row) {
    return Math.max(0, Math.round(number(row, 0))) * COLUMNS + clampInt(col, 0, COLUMNS - 1);
}

function isFree(taken, col, row, w, h) {
    if (col < 0 || row < 0 || col + w > COLUMNS)
        return false;

    for (let y = row; y < row + h; ++y) {
        for (let x = col; x < col + w; ++x) {
            if (taken[y + ":" + x])
                return false;
        }
    }
    return true;
}

// Gives every tile a place: its own cell if that is still free, else the next free one after
// it. Returns { tiles: { <id>: { col, row, w, h } }, rows }.
function pack(layout) {
    const taken = {};
    const tiles = {};
    let rows = 1;

    for (let i = 0; i < layout.length; ++i) {
        const item = layout[i] || {};
        const w = widthOf(item);
        const h = heightOf(item);
        let cell = 0;
        if (hasCell(item)) {
            const row = Math.max(0, Math.round(item.row));
            const col = clampInt(item.col, 0, COLUMNS - w);
            cell = isFree(taken, col, row, w, h) ? cellIndex(col, row) : cellIndex(item.col, item.row);
        }
        while (!isFree(taken, cell % COLUMNS, Math.floor(cell / COLUMNS), w, h))
            ++cell;

        const col = cell % COLUMNS;
        const row = Math.floor(cell / COLUMNS);
        for (let y = row; y < row + h; ++y) {
            for (let x = col; x < col + w; ++x)
                taken[y + ":" + x] = true;
        }
        tiles[item.id] = { "col": col, "row": row, "w": w, "h": h };
        rows = Math.max(rows, row + h);
    }
    return { "tiles": tiles, "rows": rows };
}

// The packed places as a layout that can be saved.
function settle(layout) {
    const tiles = pack(layout).tiles;
    return layout.map(function(item) {
        const tile = tiles[item.id];
        return { "id": item.id, "w": tile.w, "h": tile.h, "col": tile.col, "row": tile.row, "v": 2 };
    });
}

// The tiles as they are read, line by line, each with its index in the layout.
function inReadingOrder(layout) {
    const tiles = pack(layout).tiles;
    return layout.map(function(item, index) {
        return Object.assign({ "index": index }, item);
    }).sort(function(left, right) {
        return tiles[left.id].row - tiles[right.id].row || tiles[left.id].col - tiles[right.id].col;
    });
}
