.pragma library

function splitFields(line) {
    const fields = [];
    let current = "";
    let escaped = false;
    const text = String(line || "").replace(/\r$/, "");
    for (let i = 0; i < text.length; ++i) {
        const ch = text.charAt(i);
        if (escaped) {
            current += ch;
            escaped = false;
        } else if (ch === "\\") {
            escaped = true;
        } else if (ch === ":") {
            fields.push(current);
            current = "";
        } else {
            current += ch;
        }
    }
    fields.push(current + (escaped ? "\\" : ""));
    return fields;
}

function parseWifi(text) {
    const networks = [];
    const lines = String(text || "").split("\n");
    for (let i = 0; i < lines.length; ++i) {
        const fields = splitFields(lines[i]);
        if (fields.length < 4 || !fields[3])
            continue;
        const signal = Number(fields[2]);
        networks.push({
            "active": fields[0] === "*",
            "ssid": fields[1],
            "signal": fields[2].trim().length > 0 && isFinite(signal) ? Math.round(Math.max(0, Math.min(100, signal))) : -1,
            "device": fields[3]
        });
    }
    return networks;
}

// ---- Wi-Fi nearby, as backends/NearbyNetworks.qml finds it ----

// Whether this could be a password for a network of that kind, so that nobody waits for an answer
// to one that is too short.
function passwordFits(security, password) {
    if (security === "wep")
        return /^(?:.{5}|.{13}|[0-9a-f]{10}|[0-9a-f]{26})$/i.test(password);
    if (security === "wpa")
        return /^(?:.{8,63}|[0-9a-f]{64})$/i.test(password);
    return password.length > 0;
}

// For a list: each network once, with the best signal, the one in use first, then those that are
// known already, and then by their signal. One that is known but not here isn't in it.
function nearbyFrom(networks) {
    const byName = {};
    networks.forEach(function(network) {
        const here = network.specificPath !== "" && network.specificPath !== "/" || network.state !== "";
        if (!here || network.ssid === "")
            return;

        const known = byName[network.ssid];
        const better = !known || (network.state !== "") > (known.state !== "")
            || (network.state !== "") === (known.state !== "") && ((network.uuid !== "") > (known.uuid !== "")
            || (network.uuid !== "") === (known.uuid !== "") && network.signal > known.signal);
        if (better)
            byName[network.ssid] = network;
    });
    // In steps, or they would change places all the time.
    const step = function(network) { return Math.ceil(network.signal / 25); };
    return Object.keys(byName).map(function(ssid) {
        const network = byName[ssid];
        return Object.assign({}, network, { "known": network.uuid !== "" });
    }).sort(function(left, right) {
        return (right.state === "connected") - (left.state === "connected") || right.known - left.known
            || step(right) - step(left) || left.ssid.localeCompare(right.ssid);
    });
}

function signalGlyph(signal) {
    return signal > 60 ? "wifi" : signal > 30 ? "wifi-middle" : "wifi-low";
}

// The VPNs that are set up, connected or not.
function parseVpns(text) {
    const vpns = [];
    const lines = String(text || "").split("\n");
    for (let i = 0; i < lines.length; ++i) {
        const fields = splitFields(lines[i]);
        // The id becomes a part of a command.
        if (fields.length < 4 || !/^[\w-]+$/.test(fields[1]) || fields[2] !== "vpn" && fields[2] !== "wireguard")
            continue;
        vpns.push({ "name": fields[0] || fields[1], "uuid": fields[1], "active": fields[3] === "yes" });
    }
    return vpns.sort(function(left, right) { return left.name.localeCompare(right.name); });
}

function connectionRank(connection) {
    if (connection.type === "ethernet")
        return 0;
    if (connection.type === "wifi")
        return 1;
    if (connection.type === "gsm" || connection.type === "cdma")
        return 2;
    return 3;
}

function parseDevices(text) {
    const devices = [];
    const lines = String(text || "").split("\n");
    for (let i = 0; i < lines.length; ++i) {
        const fields = splitFields(lines[i]);
        if (fields.length < 4 || !fields[1] || fields[0] === "loopback"
                || (fields[2] !== "connected" && fields[2] !== "connected (externally)"))
            continue;
        // The bridge of a virtual machine or a container is no connection to anywhere.
        if (fields[0] === "bridge" && fields[2] === "connected (externally)")
            continue;
        devices.push({ "type": fields[0], "device": fields[1], "name": fields[3] && fields[3] !== "--" ? fields[3] : fields[1] });
    }
    // Prefer a physical connection over a local bridge or tunnel in the summary.
    return devices.sort(function(left, right) { return connectionRank(left) - connectionRank(right); });
}

function parseAddresses(text) {
    const addresses = [];
    const lines = String(text || "").split("\n");
    let device = "";
    for (let i = 0; i < lines.length; ++i) {
        const fields = splitFields(lines[i]);
        if (fields.length < 2)
            continue;
        if (fields[0] === "GENERAL.DEVICE") {
            device = fields[1];
        } else if (/^IP[46]\.ADDRESS\[\d+\]$/.test(fields[0]) && device && device !== "lo") {
            const address = fields[1].replace(/\/\d+$/, "");
            if (address && address !== "--" && address !== "::1" && !/^127\./.test(address))
                addresses.push({ "device": device, "address": address });
        }
    }
    return addresses;
}

function addressFor(addresses, device) {
    const matches = addresses.filter(function(address) { return address.device === device; });
    const ipv4 = matches.find(function(address) { return address.address.indexOf(":") < 0; });
    return ipv4 ? ipv4.address : matches.length > 0 ? matches[0].address : "";
}

function connectionTitle(connection, words) {
    if (connection.type === "ethernet")
        return words.wired;
    if (connection.type === "wifi")
        return words.wifi;
    if (connection.type === "gsm" || connection.type === "cdma")
        return words.mobile;
    return words.network;
}

// words: the texts to use, see Network.qml. This file has no access to the translations.
function summarize(devices, addresses, wifi, networkingEnabled, wirelessEnabled, words) {
    const connections = networkingEnabled ? devices.filter(function(device) {
        return device.type !== "wifi" || wirelessEnabled;
    }) : [];
    const primary = connections.length > 0 ? connections[0] : null;
    const wireless = connections.find(function(device) { return device.type === "wifi"; });
    const accessPoint = wireless ? wifi.find(function(network) { return network.active && network.device === wireless.device; }) : null;
    const address = primary ? addressFor(addresses, primary.device) : "";
    const title = primary ? connectionTitle(primary, words) : !networkingEnabled ? words.offline : wirelessEnabled ? words.wifi : words.network;
    const details = connections.map(function(connection) {
        const ip = addressFor(addresses, connection.device);
        return connectionTitle(connection, words) + " " + connection.name + (ip ? "\n" + connection.device + " " + ip : "");
    });
    // For a list. VPNs have one of their own, and local bridges are nobody's business.
    const listed = connections.filter(function(connection) {
        return connectionRank(connection) < 3;
    }).map(function(connection) {
        const point = connection.type !== "wifi" ? null : wifi.find(function(network) { return network.active && network.device === connection.device; });
        return {
            "type": connection.type,
            "glyph": connection.type === "ethernet" ? "ethernet" : connection.type === "wifi" ? "wifi" : "network",
            "name": connection.name,
            "kind": connectionTitle(connection, words) + (point && point.signal >= 0 ? " " + words.percent(point.signal) : ""),
            "address": addressFor(addresses, connection.device)
        };
    });
    const nothing = !networkingEnabled ? words.networkingDisabled : wirelessEnabled ? words.noConnection : words.wifiDisabled;
    return {
        "connected": primary !== null,
        "connections": listed,
        "title": title,
        "summary": primary ? primary.name : networkingEnabled ? words.disconnected : words.offline,
        "address": address,
        "detailLine": primary ? address || words.connected : nothing,
        "glyph": primary ? primary.type === "ethernet" ? "ethernet" : primary.type === "wifi" ? "wifi" : "network" : networkingEnabled && wirelessEnabled ? "wifi" : "wifi-off",
        "signal": primary && primary.type === "wifi" && accessPoint ? accessPoint.signal : -1,
        "wifiSignal": accessPoint ? accessPoint.signal : -1,
        "wifiAddress": wireless ? addressFor(addresses, wireless.device) : "",
        "wifiSummary": wireless ? accessPoint ? accessPoint.ssid || words.hiddenNetwork : wireless.name : networkingEnabled && wirelessEnabled ? words.notConnected : words.disabled,
        "detail": details.length > 0 ? details.join("\n") : networkingEnabled ? words.noConnection : words.networkingDisabled
    };
}
