.pragma library
.import "LayoutMath.js" as LayoutMath

// How the tiles make room for each other while they are edited. A tile is { id, col, row, w, h },
// and each has its own place. Nothing here changes what it is given.
//
// A tile that is dropped on others changes places with them if they fit where it has been, or
// passes them, and they close up behind it. If there is still room beside it, they move aside, and
// otherwise straight down. So as much as possible stays where it was. A row with nothing in it
// closes, but a gap in a row stays: that may be wanted.

function meet(a, b) {
    return a.col < b.col + b.w && b.col < a.col + a.w && a.row < b.row + b.h && b.row < a.row + a.h;
}

function isInside(a, b) {
    return a.col >= b.col && a.row >= b.row && a.col + a.w <= b.col + b.w && a.row + a.h <= b.row + b.h;
}

function moved(tile, cols, rows) {
    return Object.assign({}, tile, { "col": tile.col + cols, "row": tile.row + rows });
}

function rowsOf(tiles) {
    return tiles.reduce(function(rows, tile) {
        return Math.max(rows, tile.row + tile.h);
    }, 0);
}

function inOrder(tiles) {
    return tiles.slice().sort(function(a, b) {
        return a.row - b.row || a.col - b.col;
    });
}

function closeRows(tiles) {
    const used = [];
    tiles.forEach(function(tile) {
        for (let row = tile.row; row < tile.row + tile.h; ++row)
            used[row] = true;
    });
    const above = [0];
    for (let row = 0; row < rowsOf(tiles); ++row)
        above.push(above[row] + (used[row] ? 0 : 1));
    return tiles.map(function(tile) {
        return moved(tile, 0, -above[tile.row]);
    });
}

// Whatever is in the way goes straight down, and pushes what is there in turn.
function pushDown(first, others) {
    const placed = [first];
    inOrder(others).forEach(function(tile) {
        let row = tile.row;
        for (let i = 0; i < placed.length; ++i) {
            if (meet(placed[i], Object.assign({}, tile, { "row": row }))) {
                row = placed[i].row + placed[i].h;
                i = -1;
            }
        }
        placed.push(Object.assign({}, tile, { "row": row }));
    });
    return alignPushed(placed, others);
}

// Those that have got a row of their own that way begin at its left, instead of hanging
// somewhere in the middle.
function alignPushed(placed, before) {
    const order = inOrder(placed);
    const pushed = function(tile) {
        return before.some(function(other) {
            return other.id === tile.id && other.row !== tile.row;
        });
    };
    let result = [];
    for (let i = 0; i < order.length;) {
        // What hangs together, from one empty line between rows to the next.
        let end = order[i].row + order[i].h;
        let next = i + 1;
        while (next < order.length && order[next].row < end) {
            end = Math.max(end, order[next].row + order[next].h);
            ++next;
        }
        const together = order.slice(i, next);
        const spare = together.every(pushed) ? Math.min.apply(null, together.map(function(tile) {
            return tile.col;
        })) : 0;
        result = result.concat(spare > 0 ? together.map(function(tile) {
            return moved(tile, -spare, 0);
        }) : together);
        i = next;
    }
    return result;
}

// To the right (1) or to the left (-1), if there is still room for all of them. Else null.
function pushAside(first, others, way) {
    const placed = [first];
    const order = others.slice().sort(function(a, b) {
        return way * (way > 0 ? a.col - b.col : a.col + a.w - b.col - b.w);
    });
    for (const tile of order) {
        let col = tile.col;
        for (let i = 0; i < placed.length; ++i) {
            if (meet(placed[i], Object.assign({}, tile, { "col": col }))) {
                col = way > 0 ? placed[i].col + placed[i].w : placed[i].col - tile.w;
                i = -1;
            }
            if (col < 0 || col + tile.w > LayoutMath.COLUMNS)
                return null;
        }
        placed.push(Object.assign({}, tile, { "col": col }));
    }
    return placed;
}

// It passes the others in a straight line, and they close up behind it. Else null.
function slide(tile, from, others) {
    const cols = tile.col - from.col;
    const rows = tile.row - from.row;
    if (cols !== 0 && rows !== 0)
        return null;

    // What it passes, and by how much that moves the other way.
    const passed = Object.assign({}, tile);
    if (rows !== 0) {
        passed.row = rows < 0 ? tile.row : from.row + from.h;
        passed.h = Math.abs(rows);
    } else {
        passed.col = cols < 0 ? tile.col : from.col + from.w;
        passed.w = Math.abs(cols);
    }
    const inTheWay = others.filter(function(other) {
        return meet(passed, other);
    });
    const whole = inTheWay.every(function(other) {
        return isInside(other, passed);
    });
    return whole ? [tile].concat(others.map(function(other) {
        return inTheWay.includes(other) ? moved(other, -Math.sign(cols) * tile.w, -Math.sign(rows) * tile.h) : other;
    })) : null;
}

// One tile goes to a place, and the others make room. from is where it has been, or null.
// Returns the tiles and how that went: "free", "swap", "slide", "aside" or "down".
function put(tile, from, others) {
    const hit = others.filter(function(other) {
        return meet(tile, other);
    });
    if (hit.length === 0)
        return { "tiles": [tile].concat(others), "how": "free" };

    // Tiles as wide as the page are a list: there, it goes between the others.
    if (from && tile.w === LayoutMath.COLUMNS) {
        const passed = slide(tile, from, others);
        if (passed)
            return { "tiles": passed, "how": "slide" };
    }
    if (from) {
        const cols = tile.col - from.col;
        const rows = tile.row - from.row;
        let back = null;
        if (!meet(tile, from))
            back = [-cols, -rows];
        else if (rows === 0)
            back = [cols > 0 ? -tile.w : tile.w, 0];
        else if (cols === 0)
            back = [0, rows > 0 ? -tile.h : tile.h];

        const fits = back !== null && hit.every(function(other) {
            return isInside(moved(other, back[0], back[1]), from) && !meet(moved(other, back[0], back[1]), tile);
        });
        if (fits) {
            return {
                "tiles": [tile].concat(others.map(function(other) {
                    return hit.includes(other) ? moved(other, back[0], back[1]) : other;
                })),
                "how": "swap"
            };
        }
        const passed = slide(tile, from, others);
        if (passed)
            return { "tiles": passed, "how": "slide" };
    }
    const aside = pushAside(tile, others, 1) || pushAside(tile, others, -1);
    if (aside)
        return { "tiles": aside, "how": "aside" };

    return { "tiles": pushDown(tile, others), "how": "down" };
}

function split(tiles, id) {
    return {
        "one": tiles.find(function(tile) {
            return tile.id === id;
        }) || null,
        "others": tiles.filter(function(tile) {
            return tile.id !== id;
        })
    };
}

// In the order in which they were, so that nothing else changes.
function inThisOrder(tiles, order) {
    return order.map(function(id) {
        return tiles.find(function(tile) {
            return tile.id === id;
        });
    });
}

function finished(tiles, order) {
    return inThisOrder(closeRows(tiles), order);
}

function orderOf(tiles, id) {
    const order = tiles.map(function(tile) {
        return tile.id;
    });
    return order.includes(id) ? order : order.concat(id);
}

// Where a tile goes that is held with its corner at x, y, in cells, which may be between two of
// them. It isn't always the nearest place: one where the others hardly have to move is better.
// last is what this gave before; it only changes for something clearly better, or it would
// flicker at the edge between two places. way is -1 while it goes up and 1 while it goes down: then
// it passes a tall one after a short way, and not only once it is past its middle.
// Returns { tiles, col, row, how }.
function drop(tiles, item, x, y, last, way) {
    const parts = split(tiles, item.id);
    const order = orderOf(tiles, item.id);
    const rows = Math.max(1, rowsOf(tiles));
    const end = rowsOf(parts.others);
    const furthest = LayoutMath.COLUMNS - item.w;
    const wantedCol = Math.max(0, Math.min(furthest, x));
    const wantedRow = Math.max(0, Math.min(end, y));
    // In cells. Down is dear: if one can change places a cell further on, that is meant, and the
    // rows below shouldn't jump on the way there.
    const costs = { "free": 0, "swap": 0.1, "slide": 0.1, "aside": 0.5, "down": 1 };
    // Where it has been, the rows may close, and then everything below is seen higher up.
    const lowest = Math.min(end, Math.ceil(wantedRow + 1) + (parts.one ? item.h : 0));
    const places = [];
    if (parts.one && way) {
        // The next one in that direction where it can pass the others.
        for (let row = way < 0 ? Math.floor(wantedRow) : Math.ceil(wantedRow); row >= 0 && row <= end; row += way) {
            const how = row === parts.one.row ? "" : put(Object.assign({}, item, { "col": parts.one.col, "row": row }), parts.one, parts.others).how;
            if (how === "swap" || how === "slide") {
                places.push({ "col": parts.one.col, "row": row, "least": 0 });
                break;
            }
        }
    }
    for (let row = Math.max(0, Math.floor(wantedRow - 1)); row <= lowest; ++row) {
        for (let col = Math.max(0, Math.floor(wantedCol - 1)); col <= Math.min(furthest, Math.ceil(wantedCol + 1)); ++col)
            places.push({ "col": col, "row": row, "least": Math.hypot(col - wantedCol, Math.max(0, wantedRow - row, row - item.h - wantedRow)) });
    }
    // The nearest first: most of the others can't be better then, and needn't be tried.
    places.sort(function(a, b) {
        return a.least - b.least || a.row - b.row;
    });
    let best = null;
    for (const at of places) {
        if (best && at.least - 0.2 >= best.cost)
            break;

        const result = put(Object.assign({}, item, { "col": at.col, "row": at.row }), parts.one, parts.others);
        const after = closeRows(result.tiles);
        const place = after.find(function(tile) {
            return tile.id === item.id;
        });
        const kept = last && last.col === place.col && last.row === place.row && last.how === result.how;
        const rowsAway = Math.abs(place.row - wantedRow);
        const passes = (result.how === "swap" || result.how === "slide") && way && (place.row - wantedRow) * way > 0;
        const cost = Math.hypot(place.col - wantedCol, passes ? Math.min(rowsAway, 0.6 + 0.02 * rowsAway) : rowsAway) + costs[result.how] + 0.12 * Math.max(0, rowsOf(after) - rows) - (kept ? 0.2 : 0);
        if (!best || cost < best.cost - 1e-6)
            best = { "tiles": after, "col": place.col, "row": place.row, "how": result.how, "cost": cost };
    }
    best.tiles = inThisOrder(best.tiles, order);
    return best;
}

// A tile gets a new size and maybe another column, when it is pulled at its left edge. wanted is
// { col, w, h }. The others go aside if there is room, and otherwise down.
function resize(tiles, id, wanted) {
    const parts = split(tiles, id);
    if (!parts.one)
        return tiles;

    const size = LayoutMath.clampSize(id, wanted.w, wanted.h);
    const end = parts.one.col + parts.one.w;
    const left = wanted.col !== undefined && wanted.col !== parts.one.col;
    // At its left edge it is held by the right one.
    const col = left ? Math.max(0, end - size.w) : Math.min(parts.one.col, LayoutMath.COLUMNS - size.w);
    const tile = Object.assign({}, parts.one, { "col": col, "w": left ? end - col : size.w, "h": size.h });
    // In the direction in which it grows.
    const way = col < parts.one.col ? -1 : 1;
    const result = parts.others.some(function(other) {
        return meet(tile, other);
    }) ? pushAside(tile, parts.others, way) || pushDown(tile, parts.others) : [tile].concat(parts.others);
    return finished(result, orderOf(tiles, id));
}

// A new one goes to the first gap that is large enough, or to the end.
function add(tiles, item) {
    const end = rowsOf(tiles);
    for (let row = 0; row <= end; ++row) {
        for (let col = 0; col <= LayoutMath.COLUMNS - item.w; ++col) {
            const tile = Object.assign({}, item, { "col": col, "row": row });
            const free = !tiles.some(function(other) {
                return meet(tile, other);
            });
            if (free && (row === end || row + item.h <= end))
                return tiles.concat(tile);
        }
    }
    return tiles;
}

function remove(tiles, id) {
    const rest = split(tiles, id).others;
    return rest.length > 0 ? closeRows(rest) : tiles;
}

// One step with an arrow key: to the next place in that direction where the others hardly have to
// move. If there is none, they are pushed down.
function step(tiles, id, cols, rows) {
    const parts = split(tiles, id);
    if (!parts.one)
        return tiles;

    const order = orderOf(tiles, id);
    const end = rowsOf(parts.others);
    let pushed = null;
    for (let i = 1; i <= Math.max(LayoutMath.COLUMNS, end); ++i) {
        const tile = moved(parts.one, cols * i, rows * i);
        if (tile.col < 0 || tile.col + tile.w > LayoutMath.COLUMNS || tile.row < 0 || tile.row > end)
            break;

        const result = put(tile, parts.one, parts.others);
        const after = finished(result.tiles, order);
        if (LayoutMath.samePlaces(after, tiles))
            continue;

        if (result.how !== "down")
            return after;

        pushed = pushed || after;
    }
    return pushed || tiles;
}
