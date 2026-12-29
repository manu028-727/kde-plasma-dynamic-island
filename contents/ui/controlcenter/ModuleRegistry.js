.pragma library

const modules = [
    { "id": "userPower", "glyph": "user", "defaultW": 6, "defaultH": 2, "maxH": 3 },
    { "id": "volume", "glyph": "speaker", "defaultW": 1, "defaultH": 4 },
    { "id": "brightness", "glyph": "brightness", "defaultW": 1, "defaultH": 4 },
    { "id": "wifi", "glyph": "wifi", "defaultW": 2, "defaultH": 2 },
    { "id": "wifiDevices", "glyph": "network", "defaultW": 4, "defaultH": 3 },
    { "id": "bluetooth", "glyph": "bluetooth", "defaultW": 2, "defaultH": 2 },
    { "id": "bluetoothDiscovery", "glyph": "bluetooth", "defaultW": 4, "defaultH": 3 },
    { "id": "soundOutput", "glyph": "headphones", "defaultW": 4, "defaultH": 3 },
    { "id": "appVolumes", "glyph": "mixer", "defaultW": 4, "defaultH": 3 },
    { "id": "microphone", "glyph": "mic", "defaultW": 1, "defaultH": 4 },
    { "id": "doNotDisturb", "glyph": "bell-off", "defaultW": 2, "defaultH": 2 },
    { "id": "notifications", "glyph": "bell", "defaultW": 8, "defaultH": 6, "minW": 2, "minH": 2 },
    { "id": "batteryStatus", "glyph": "battery", "defaultW": 2, "defaultH": 2 },
    { "id": "batteryPercent", "glyph": "battery", "defaultW": 2, "defaultH": 2 },
    { "id": "powerMode", "glyph": "gauge", "defaultW": 2, "defaultH": 2 },
    { "id": "appearanceMode", "glyph": "contrast", "defaultW": 2, "defaultH": 2 },
    { "id": "theme", "glyph": "palette", "defaultW": 2, "defaultH": 2 },
    { "id": "media", "glyph": "music", "defaultW": 6, "defaultH": 3, "minW": 2, "minH": 2 },
    { "id": "kdeConnect", "glyph": "phone", "defaultW": 8, "defaultH": 4 },
    { "id": "focusTimer", "glyph": "focus", "defaultW": 2, "defaultH": 2 },
    { "id": "plainTimer", "glyph": "timer", "defaultW": 2, "defaultH": 2 },
    { "id": "settings", "glyph": "settings", "defaultW": 2, "defaultH": 1 }
];

const defaultLayoutItems = [
    { "id": "focusTimer", "w": 2, "h": 2, "v": 2, "col": 0, "row": 8 },
    { "id": "plainTimer", "w": 2, "h": 2, "v": 2, "col": 2, "row": 8 },
    { "id": "doNotDisturb", "w": 2, "h": 2, "v": 2, "col": 4, "row": 8 },
    { "id": "appearanceMode", "w": 2, "h": 2, "v": 2, "col": 6, "row": 8 },
    { "id": "soundOutput", "w": 4, "h": 3, "v": 2, "col": 0, "row": 10 },
    { "id": "appVolumes", "w": 4, "h": 3, "v": 2, "col": 4, "row": 10 },
    { "id": "settings", "w": 2, "h": 1, "v": 2, "col": 6, "row": 4 },
    { "id": "notifications", "w": 8, "h": 6, "v": 2, "col": 0, "row": 17 },
    { "id": "kdeConnect", "w": 8, "h": 4, "v": 2, "col": 0, "row": 13 },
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
    return { "id": id, "glyph": "settings", "defaultW": 2, "defaultH": 2 };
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
