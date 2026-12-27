.pragma library

// Reads the output of bluetoothctl.

function field(text, name) {
    const lines = String(text || "").split("\n");
    for (let i = 0; i < lines.length; ++i) {
        const line = lines[i].trim();
        if (line.indexOf(name + ":") === 0)
            return line.slice(name.length + 1).trim();
    }
    return "";
}

// "bluetoothctl show"
function parseController(text) {
    return {
        "available": /Controller |Powered:|Alias:/.test(String(text || "")),
        "powered": field(text, "Powered") === "yes",
        "name": field(text, "Alias") || field(text, "Name")
    };
}

// "bluetoothctl devices Connected": one "Device <address> <name>" per line.
function parseDevices(text) {
    const names = [];
    const lines = String(text || "").split("\n");
    for (let i = 0; i < lines.length; ++i) {
        const line = lines[i].trim();
        if (line.length === 0)
            continue;

        const parts = line.split(/\s+/);
        names.push(parts.length > 2 ? parts.slice(2).join(" ") : line);
    }
    return names;
}
