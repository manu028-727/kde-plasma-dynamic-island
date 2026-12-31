.pragma library
.import "LayoutMath.js" as LayoutMath
.import "ModuleRegistry.js" as ModuleRegistry

// Layouts of the control center with a name. Those that somebody has saved are kept as JSON:
// { "own": [{ "name": "Evening", "tiles": [...] }] }.
const MAX_NAME = 40;
const MAX_COUNT = 40;

function tilesFrom(value) {
    if (!Array.isArray(value) || value.length === 0)
        return null;

    // One without any tile that is known would become the default.
    const known = value.some(function(item) {
        return item && (ModuleRegistry.has(item.id) || ModuleRegistry.successorOf(item.id) !== "");
    });
    return known ? LayoutMath.modern(value) : null;
}

// Reads what an earlier version, or a person, may have written.
function parse(text) {
    let stored = null;
    try {
        stored = JSON.parse(text || "{}");
    } catch (e) {
        console.warn("Dynamic Island: ignoring damaged presets:", e);
    }
    const own = [];
    if (stored && Array.isArray(stored.own)) {
        stored.own.slice(0, MAX_COUNT).forEach(function(preset) {
            const tiles = tilesFrom(preset ? preset.tiles : null);
            const name = cleaned(preset ? preset.name : "");
            if (tiles && name.length > 0)
                own.push({ "name": name, "tiles": tiles });
        });
    }
    return own;
}

function serialize(own) {
    return own.length > 0 ? JSON.stringify({ "own": own }) : "";
}

function cleaned(name) {
    return String(name === undefined || name === null ? "" : name).replace(/\s+/g, " ").trim().slice(0, MAX_NAME);
}

// The name, with a number after it if there is one like it already.
function freeName(name, taken) {
    const lower = taken.map(function(other) {
        return other.toLowerCase();
    });
    let free = name;
    for (let number = 2; lower.includes(free.toLowerCase()); ++number)
        free = name + " " + number;
    return free;
}

function same(left, right) {
    return ModuleRegistry.signature(LayoutMath.settle(left)) === ModuleRegistry.signature(LayoutMath.settle(right));
}

// The ones with this one changed, or without it if change returns null.
function changed(own, index, change) {
    return own.map(function(preset, i) {
        return i === index ? change(preset) : preset;
    }).filter(function(preset) {
        return preset !== null;
    });
}
