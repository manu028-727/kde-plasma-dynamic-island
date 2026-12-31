.pragma library

// Every tile, with its group on the page for adding tiles, and the size that it begins with.
const modules = [
    { "id": "userPower", "glyph": "user", "group": "system", "defaultW": 6, "defaultH": 2, "maxH": 3 },
    { "id": "volume", "glyph": "speaker", "group": "sound", "defaultW": 1, "defaultH": 4 },
    { "id": "brightness", "glyph": "brightness", "group": "system", "defaultW": 1, "defaultH": 4 },
    { "id": "wifiDevices", "glyph": "network", "group": "devices", "defaultW": 4, "defaultH": 3 },
    { "id": "bluetoothDiscovery", "glyph": "bluetooth", "group": "devices", "defaultW": 4, "defaultH": 3 },
    { "id": "soundOutput", "glyph": "headphones", "group": "sound", "defaultW": 4, "defaultH": 3 },
    { "id": "appVolumes", "glyph": "mixer", "group": "sound", "defaultW": 4, "defaultH": 3 },
    { "id": "microphone", "glyph": "mic", "group": "sound", "defaultW": 1, "defaultH": 4 },
    { "id": "doNotDisturb", "glyph": "bell-off", "group": "system", "defaultW": 2, "defaultH": 2 },
    { "id": "notifications", "glyph": "bell", "group": "system", "defaultW": 8, "defaultH": 6, "minW": 2, "minH": 2 },
    { "id": "batteryStatus", "glyph": "battery", "group": "system", "defaultW": 2, "defaultH": 2 },
    { "id": "powerMode", "glyph": "gauge", "group": "system", "defaultW": 2, "defaultH": 2 },
    { "id": "appearanceMode", "glyph": "contrast", "group": "system", "defaultW": 2, "defaultH": 2 },
    { "id": "theme", "glyph": "palette", "group": "system", "defaultW": 2, "defaultH": 2 },
    { "id": "media", "glyph": "music", "group": "sound", "defaultW": 6, "defaultH": 3, "minW": 2, "minH": 2 },
    { "id": "kdeConnect", "glyph": "phone", "group": "devices", "defaultW": 8, "defaultH": 4 },
    { "id": "plainTimer", "glyph": "timer", "group": "time", "defaultW": 2, "defaultH": 2 },
    { "id": "settings", "glyph": "settings", "group": "system", "defaultW": 2, "defaultH": 1 }
];

// Tiles of earlier versions, and the one that does their work now. Up to 0.9.6, some of them did
// nearly the same.
const successors = {
    "wifi": "wifiDevices",
    "bluetooth": "bluetoothDiscovery",
    "batteryPercent": "batteryStatus",
    "focusTimer": "plainTimer"
};

// "" if it hasn't gone.
function successorOf(id) {
    return successors[id] || "";
}

// The sizes that are offered for a tile: those in which it shows something else. Any other size
// between its smallest and its largest is possible as well.
const sizes = {
    "userPower": [[2, 2], [4, 2], [6, 2], [8, 2], [8, 3]],
    "volume": [[1, 3], [1, 4], [4, 1], [8, 1], [4, 2]],
    "brightness": [[1, 3], [1, 4], [4, 1], [8, 1], [4, 2]],
    "wifiDevices": [[1, 1], [2, 2], [4, 1], [4, 3], [8, 4]],
    "bluetoothDiscovery": [[1, 1], [2, 2], [4, 1], [4, 3], [8, 4]],
    "soundOutput": [[1, 1], [2, 2], [4, 1], [4, 3], [8, 4]],
    "appVolumes": [[1, 1], [2, 2], [4, 1], [4, 3], [8, 4]],
    "microphone": [[1, 3], [1, 4], [4, 1], [8, 1], [4, 2]],
    "doNotDisturb": [[1, 1], [2, 2], [4, 1], [4, 2]],
    "notifications": [[2, 2], [4, 4], [8, 4], [8, 6]],
    "batteryStatus": [[1, 1], [2, 2], [4, 1], [4, 3]],
    "powerMode": [[1, 1], [2, 2], [4, 1], [4, 2]],
    "appearanceMode": [[1, 1], [2, 2], [4, 1]],
    "theme": [[1, 1], [2, 2], [4, 1]],
    "media": [[2, 2], [4, 2], [6, 2], [6, 3], [8, 3]],
    "kdeConnect": [[1, 1], [2, 2], [4, 1], [4, 3], [8, 4]],
    "plainTimer": [[1, 1], [2, 1], [2, 2], [4, 1], [4, 2]],
    "settings": [[1, 1], [2, 1], [4, 1], [4, 3], [8, 2]]
};

function sizesOf(id) {
    return sizes[id] || [[1, 1], [2, 2], [4, 2]];
}

// What is wanted every day, in as little room as it needs: eleven rows, which is less than two
// thirds of most screens. The small tiles open their whole list with a click.
const defaultLayoutItems = [
    { "id": "userPower", "w": 6, "h": 2, "v": 2, "col": 0, "row": 0 },
    { "id": "volume", "w": 1, "h": 4, "v": 2, "col": 6, "row": 0 },
    { "id": "brightness", "w": 1, "h": 4, "v": 2, "col": 7, "row": 0 },
    { "id": "media", "w": 6, "h": 2, "v": 2, "col": 0, "row": 2 },
    { "id": "wifiDevices", "w": 2, "h": 2, "v": 2, "col": 0, "row": 4 },
    { "id": "bluetoothDiscovery", "w": 2, "h": 2, "v": 2, "col": 2, "row": 4 },
    { "id": "soundOutput", "w": 2, "h": 2, "v": 2, "col": 4, "row": 4 },
    { "id": "doNotDisturb", "w": 2, "h": 2, "v": 2, "col": 6, "row": 4 },
    { "id": "notifications", "w": 8, "h": 4, "v": 2, "col": 0, "row": 6 },
    { "id": "kdeConnect", "w": 4, "h": 1, "v": 2, "col": 0, "row": 10 },
    { "id": "plainTimer", "w": 2, "h": 1, "v": 2, "col": 4, "row": 10 },
    { "id": "settings", "w": 2, "h": 1, "v": 2, "col": 6, "row": 10 }
];

// A row of small buttons for what is switched often, and the devices with what they can do.
const buttonLayoutItems = [
    { "id": "userPower", "w": 6, "h": 2, "v": 2, "col": 0, "row": 0 },
    { "id": "volume", "w": 1, "h": 4, "v": 2, "col": 6, "row": 0 },
    { "id": "brightness", "w": 1, "h": 4, "v": 2, "col": 7, "row": 0 },
    { "id": "media", "w": 6, "h": 2, "v": 2, "col": 0, "row": 2 },
    { "id": "wifiDevices", "w": 4, "h": 1, "v": 2, "col": 0, "row": 4 },
    { "id": "bluetoothDiscovery", "w": 4, "h": 1, "v": 2, "col": 4, "row": 4 },
    { "id": "doNotDisturb", "w": 1, "h": 1, "v": 2, "col": 0, "row": 5 },
    { "id": "plainTimer", "w": 1, "h": 1, "v": 2, "col": 1, "row": 5 },
    { "id": "batteryStatus", "w": 1, "h": 1, "v": 2, "col": 2, "row": 5 },
    { "id": "appearanceMode", "w": 1, "h": 1, "v": 2, "col": 3, "row": 5 },
    { "id": "powerMode", "w": 1, "h": 1, "v": 2, "col": 4, "row": 5 },
    { "id": "soundOutput", "w": 1, "h": 1, "v": 2, "col": 5, "row": 5 },
    { "id": "theme", "w": 1, "h": 1, "v": 2, "col": 6, "row": 5 },
    { "id": "settings", "w": 1, "h": 1, "v": 2, "col": 7, "row": 5 },
    { "id": "kdeConnect", "w": 8, "h": 3, "v": 2, "col": 0, "row": 6 },
    { "id": "notifications", "w": 8, "h": 4, "v": 2, "col": 0, "row": 9 }
];

// The devices next to the shortcuts to the settings.
const deviceLayoutItems = [
    { "id": "userPower", "w": 6, "h": 2, "v": 2, "col": 0, "row": 0 },
    { "id": "volume", "w": 1, "h": 4, "v": 2, "col": 6, "row": 0 },
    { "id": "brightness", "w": 1, "h": 4, "v": 2, "col": 7, "row": 0 },
    { "id": "media", "w": 6, "h": 2, "v": 2, "col": 0, "row": 2 },
    { "id": "wifiDevices", "w": 2, "h": 2, "v": 2, "col": 0, "row": 4 },
    { "id": "bluetoothDiscovery", "w": 2, "h": 2, "v": 2, "col": 2, "row": 4 },
    { "id": "soundOutput", "w": 2, "h": 2, "v": 2, "col": 4, "row": 4 },
    { "id": "doNotDisturb", "w": 2, "h": 2, "v": 2, "col": 6, "row": 4 },
    { "id": "kdeConnect", "w": 4, "h": 3, "v": 2, "col": 0, "row": 6 },
    { "id": "settings", "w": 4, "h": 3, "v": 2, "col": 4, "row": 6 },
    { "id": "notifications", "w": 8, "h": 4, "v": 2, "col": 0, "row": 9 }
];

// The defaults of earlier versions, as signature() writes them: from 0.4, 0.6, 0.7.2 and 0.9.1 on. Up to
// 0.9.0, going back to the default and saving it stored the default of that day. Whoever did that
// wants the default, and not that one.
const formerDefaults = [
    "appearanceMode:4,2,4,8 bluetoothDiscovery:4,3,4,5 brightness:1,4,7,0 focusTimer:4,2,0,8 kdeConnect:8,4,0,10 media:6,3,0,2 notifications:8,6,0,14 settings:2,1,6,4 userPower:6,2,0,0 volume:1,4,6,0 wifiDevices:4,3,0,5",
    "appVolumes:4,3,4,10 appearanceMode:2,2,6,8 bluetoothDiscovery:4,3,4,5 brightness:1,4,7,0 doNotDisturb:2,2,4,8 focusTimer:4,2,0,8 kdeConnect:8,4,0,13 media:6,3,0,2 notifications:8,6,0,17 settings:2,1,6,4 soundOutput:4,3,0,10 userPower:6,2,0,0 volume:1,4,6,0 wifiDevices:4,3,0,5",
    "appVolumes:4,3,4,10 appearanceMode:2,2,6,8 bluetoothDiscovery:4,3,4,5 brightness:1,4,7,0 doNotDisturb:2,2,4,8 focusTimer:2,2,0,8 kdeConnect:8,4,0,13 media:6,3,0,2 notifications:8,6,0,17 plainTimer:2,2,2,8 settings:2,1,6,4 soundOutput:4,3,0,10 userPower:6,2,0,0 volume:1,4,6,0 wifiDevices:4,3,0,5",
    "bluetoothDiscovery:2,2,2,4 brightness:1,4,7,0 doNotDisturb:2,2,6,4 focusTimer:2,1,4,10 kdeConnect:4,1,0,10 media:6,2,0,2 notifications:8,4,0,6 settings:2,1,6,10 soundOutput:2,2,4,4 userPower:6,2,0,0 volume:1,4,6,0 wifiDevices:2,2,0,4"
];

function signature(layout) {
    return layout.map(function(item) {
        return item.id + ":" + [item.w, item.h, item.col, item.row].join();
    }).sort().join(" ");
}

// Whether it is the default, of this version or of an earlier one.
function isDefault(layout) {
    const written = signature(layout);
    return written === signature(defaultLayoutItems) || formerDefaults.includes(written);
}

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

// Those that come with the island, the default first. Their names are in ControlLayout.qml.
function shippedLayouts() {
    return [defaultLayoutItems, buttonLayoutItems, deviceLayoutItems].map(function(items) {
        return items.map(function(item) {
            return Object.assign({}, item);
        });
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
