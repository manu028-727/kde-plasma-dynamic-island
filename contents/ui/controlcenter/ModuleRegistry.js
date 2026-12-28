.pragma library

const modules = [
    { "id": "userPower", "name": "User + Power", "glyph": "user", "defaultW": 6, "defaultH": 2, "maxH": 3 },
    { "id": "volume", "name": "Volume", "glyph": "speaker", "defaultW": 1, "defaultH": 4 },
    { "id": "brightness", "name": "Brightness", "glyph": "brightness", "defaultW": 1, "defaultH": 4 },
    { "id": "wifi", "name": "Wi-Fi", "glyph": "wifi", "defaultW": 2, "defaultH": 2 },
    { "id": "wifiDevices", "name": "Network", "glyph": "network", "defaultW": 4, "defaultH": 3 },
    { "id": "bluetooth", "name": "Bluetooth", "glyph": "bluetooth", "defaultW": 2, "defaultH": 2 },
    { "id": "bluetoothDiscovery", "name": "Bluetooth Discovery", "glyph": "bluetooth", "defaultW": 4, "defaultH": 3 },
    { "id": "notifications", "name": "Notifications", "glyph": "bell", "defaultW": 8, "defaultH": 6, "minW": 2, "minH": 2 },
    { "id": "batteryStatus", "name": "Battery Status", "glyph": "battery", "defaultW": 2, "defaultH": 2 },
    { "id": "batteryPercent", "name": "Battery %", "glyph": "battery", "defaultW": 2, "defaultH": 2 },
    { "id": "powerMode", "name": "Power Mode", "glyph": "gauge", "defaultW": 2, "defaultH": 2 },
    { "id": "appearanceMode", "name": "Light / Dark", "glyph": "contrast", "defaultW": 2, "defaultH": 2 },
    { "id": "theme", "name": "Theme", "glyph": "palette", "defaultW": 2, "defaultH": 2 },
    { "id": "media", "name": "Media", "glyph": "music", "defaultW": 6, "defaultH": 3, "minW": 2, "minH": 2 },
    { "id": "kdeConnect", "name": "KDE Connect", "glyph": "phone", "defaultW": 8, "defaultH": 4 },
    { "id": "focusTimer", "name": "Focus Timer", "glyph": "timer", "defaultW": 4, "defaultH": 2 },
    { "id": "settings", "name": "Settings", "glyph": "settings", "defaultW": 2, "defaultH": 1 }
];

const defaultLayoutItems = [
    { "id": "focusTimer", "w": 4, "h": 2, "v": 2, "col": 0, "row": 8 },
    { "id": "appearanceMode", "w": 4, "h": 2, "v": 2, "col": 4, "row": 8 },
    { "id": "settings", "w": 2, "h": 1, "v": 2, "col": 6, "row": 4 },
    { "id": "notifications", "w": 8, "h": 6, "v": 2, "col": 0, "row": 14 },
    { "id": "kdeConnect", "w": 8, "h": 4, "v": 2, "col": 0, "row": 10 },
    { "id": "volume", "w": 1, "h": 4, "v": 2, "col": 6, "row": 0 },
    { "id": "brightness", "w": 1, "h": 4, "v": 2, "col": 7, "row": 0 },
    { "id": "bluetoothDiscovery", "w": 4, "h": 3, "v": 2, "col": 4, "row": 5 },
    { "id": "wifiDevices", "w": 4, "h": 3, "v": 2, "col": 0, "row": 5 },
    { "id": "media", "w": 6, "h": 3, "v": 2, "col": 0, "row": 2 },
    { "id": "userPower", "w": 6, "h": 2, "v": 2, "col": 0, "row": 0 }
];

function allModules() {
    return modules.map(function(module) {
        return Object.assign({}, module);
    });
}

function has(id) {
    return modules.some(function(module) {
        return module.id === id;
    });
}

function info(id) {
    for (let i = 0; i < modules.length; ++i) {
        if (modules[i].id === id)
            return Object.assign({}, modules[i]);
    }
    return { "id": id, "name": id, "glyph": "settings", "defaultW": 2, "defaultH": 2 };
}

function defaultLayout() {
    return defaultLayoutItems.map(function(item) {
        return Object.assign({}, item);
    });
}

function minSize(id) {
    const module = info(id);
    return {
        "w": module.minW || 1,
        "h": module.minH || 1
    };
}

function maxSize(id) {
    const module = info(id);
    return {
        "w": module.maxW || 8,
        "h": module.maxH || 6
    };
}

function defaultSize(id) {
    const module = info(id);
    return {
        "id": id,
        "w": module.defaultW || 2,
        "h": module.defaultH || 2,
        "v": 2
    };
}
