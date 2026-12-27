.pragma library

// Reads the output of "kdeconnect-cli --list-devices":
//   - Phone: 0123abcd (paired and reachable)

function tidy(text) {
    return String(text || "").replace(/\s+/g, " ").trim();
}

function parseLine(line) {
    let text = tidy(line);
    if (text.length === 0 || text.indexOf("0 devices found") !== -1 || text.indexOf("No devices") !== -1)
        return null;

    if (text.indexOf("- ") === 0)
        text = text.slice(2);

    let name = text;
    let id = "";
    let status = "";
    const current = text.match(/^(.*?):\s*([^()\s]+)\s*(?:\((.*)\))?$/);
    if (current) {
        name = tidy(current[1]);
        id = tidy(current[2]);
        status = tidy(current[3]);
    } else {
        // Older versions: "Phone (id: 0123abcd) - reachable"
        const older = text.match(/^(.*?)\s+-\s+(.*)$/);
        if (older) {
            name = tidy(older[1]);
            status = tidy(older[2]);
        }
        const inlineId = name.match(/^(.*?)\s*\(id:\s*([^)]+)\)$/i);
        if (inlineId) {
            name = tidy(inlineId[1]);
            id = tidy(inlineId[2]);
        }
    }
    if (name.length === 0)
        return null;

    status = status.replace(/\band\b/gi, ",").replace(/\s*,\s*/g, ", ");
    return {
        "name": name,
        "id": id,
        "status": status || "available",
        "reachable": /\b(reachable|available)\b/i.test(status),
        "paired": /\b(paired|trusted)\b/i.test(status)
    };
}

function parseDevices(text) {
    const devices = [];
    const seen = {};
    const lines = String(text || "").split("\n");
    for (let i = 0; i < lines.length; ++i) {
        const device = parseLine(lines[i]);
        if (!device || seen[device.id || device.name])
            continue;

        seen[device.id || device.name] = true;
        devices.push(device);
    }
    return devices;
}

// A device id is put into a shell command.
function shellQuote(text) {
    return "'" + String(text || "").replace(/'/g, "'\"'\"'") + "'";
}
