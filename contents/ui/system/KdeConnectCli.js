.pragma library

// Reads the output of "kdeconnect-cli --list-devices", in English:
//   - Phone: 0123abcd (paired and reachable)
// Newer versions also say where a reachable one is:
//   - Phone: 0123abcd on 192.0.2.7 via LAN (paired and reachable)

function tidy(text) {
    return String(text || "").replace(/\s+/g, " ").trim();
}

function parseLine(line) {
    let text = tidy(line);
    // The last line only says how many there are.
    if (text.indexOf("- ") !== 0 && !/\(id:/i.test(text))
        return null;

    text = text.replace(/^- /, "");

    let name = text;
    let id = "";
    let status = "";
    const current = text.match(/^(.*?):\s*([^()\s]+)(?:\s+on\s.*?)?\s*(?:\(([^()]*)\))?$/);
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

    return {
        "name": name,
        "id": id,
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
