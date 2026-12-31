.pragma library
.import "ModuleRegistry.js" as ModuleRegistry

// Where the control center's tiles go. A layout is a list of { id, w, h, col, row, v }, in
// cells of a grid that is COLUMNS wide. It is saved as JSON; "v": 2 marks today's cell size,
// anything older used cells twice as large. Nothing here changes the layout it is given.

const COLUMNS = 8;
const MAX_HEIGHT = 6;
const MAX_ROWS = 64;
// The id of the gap that is kept free under a dragged tile.
const PLACEHOLDER = "__dropPlaceholder";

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

// Reads what an earlier version, or a person, may have written.
function sanitize(layout) {
    const out = [];
    const seen = {};
    for (let i = 0; i < layout.length; ++i) {
        const item = layout[i] || {};
        if (!ModuleRegistry.has(item.id) || seen[item.id])
            continue;

        const scale = item.v === 2 ? 1 : 2;
        const size = clampSize(item.id, number(item.w, 1) * scale, number(item.h, 1) * scale);
        const tile = { "id": item.id, "w": size.w, "h": size.h, "v": 2 };
        if (hasCell(item)) {
            tile.col = clampInt(item.col, 0, COLUMNS - size.w);
            tile.row = clampInt(item.row, 0, MAX_ROWS - size.h);
        }
        seen[item.id] = true;
        out.push(tile);
    }
    return out.length > 0 ? out : ModuleRegistry.defaultLayout();
}

function parse(text) {
    let layout = null;
    try {
        layout = JSON.parse(text || "[]");
    } catch (e) {
        console.warn("Dynamic Island: ignoring a damaged control center layout:", e);
    }
    if (!Array.isArray(layout) || layout.length === 0)
        return ModuleRegistry.defaultLayout();

    const tiles = sanitize(layout);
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

function overlaps(item, col, row, w, h) {
    return hasCell(item) && col < item.col + widthOf(item) && col + w > item.col
        && row < item.row + heightOf(item) && row + h > item.row;
}

// Puts a tile at a cell. Whatever is in its way, anywhere under it, comes after it in the
// list and so makes room when the layout is packed.
function insertAt(layout, item, col, row) {
    const added = Object.assign({}, item, { "col": clampInt(col, 0, COLUMNS - widthOf(item)), "row": Math.max(0, Math.round(row)) });
    const target = cellIndex(added.col, added.row);
    const order = function(tile) {
        return hasCell(tile) ? cellIndex(tile.col, tile.row) : Infinity;
    };
    const ordered = clone(layout).sort(function(left, right) {
        return order(left) === order(right) ? 0 : order(left) - order(right);
    });
    const at = ordered.findIndex(function(tile) {
        return overlaps(tile, added.col, added.row, widthOf(added), heightOf(added)) || order(tile) >= target;
    });
    ordered.splice(at < 0 ? ordered.length : at, 0, added);
    return ordered;
}

// Changes a tile's size. It keeps its corner and the others make room.
function resize(layout, index, w, h) {
    const rest = clone(layout);
    const item = rest.splice(index, 1)[0];
    const place = pack([item].concat(rest)).tiles[item.id];
    const size = clampSize(item.id, w, h);
    return [Object.assign(item, size, { "col": clampInt(place.col, 0, COLUMNS - size.w), "row": place.row, "v": 2 })].concat(rest);
}

function without(layout, index) {
    return clone(layout).filter(function(item, i) {
        return i !== index;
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

// One step with the keyboard. It moves past whatever is in its way.
function moveBy(layout, index, cols, rows) {
    const item = layout[index];
    const place = pack(layout).tiles[item.id];
    const col = clampInt(place.col + cols, 0, COLUMNS - place.w);
    const row = Math.max(0, place.row + rows);
    return col === place.col && row === place.row ? layout : insertAt(without(layout, index), item, col, row);
}
