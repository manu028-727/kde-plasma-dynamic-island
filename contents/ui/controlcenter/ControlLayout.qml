import QtQuick
import "LayoutMath.js" as LayoutMath
import "ModuleRegistry.js" as ModuleRegistry

// The tiles of the control center: the saved ones, or a draft of them while they are edited.
QtObject {
    id: layout

    property string savedText: ""
    readonly property var saved: LayoutMath.parse(savedText)
    property var draft: []
    property bool editing: false
    // When that began, and when it was over.
    property double editingSince: 0
    property double editedUntil: 0

    readonly property var tiles: editing ? draft : saved
    readonly property bool changed: editing && !LayoutMath.same(draft, saved)
    readonly property var modules: ModuleRegistry.allModules()
    // Here because ModuleRegistry.js has no access to the translations.
    readonly property var names: ({
        "userPower": i18n("User + Power"),
        "volume": i18n("Volume"),
        "brightness": i18n("Brightness"),
        "wifi": i18n("Wi-Fi"),
        "wifiDevices": i18n("Network"),
        "bluetooth": i18n("Bluetooth"),
        "bluetoothDiscovery": i18n("Bluetooth Devices"),
        "soundOutput": i18n("Sound Output"),
        "appVolumes": i18n("App Volumes"),
        "microphone": i18n("Microphone"),
        "doNotDisturb": i18n("Do Not Disturb"),
        "notifications": i18n("Notifications"),
        "batteryStatus": i18n("Battery Status"),
        "batteryPercent": i18n("Battery %"),
        "powerMode": i18n("Power Mode"),
        "appearanceMode": i18n("Light / Dark"),
        "theme": i18n("Theme"),
        "media": i18n("Media"),
        "kdeConnect": "KDE Connect",
        "focusTimer": i18n("Focus Timer"),
        "plainTimer": i18n("Timer"),
        "settings": i18n("Settings")
    })

    signal saveRequested(string text)

    function beginEdit() {
        editingSince = Date.now();
        draft = saved;
        editing = true;
    }

    function saveEdit() {
        if (changed)
            saveRequested(JSON.stringify(draft));

        editedUntil = Date.now();
        editing = false;
    }

    function cancelEdit() {
        editedUntil = Date.now();
        editing = false;
    }

    function resetToDefault() {
        draft = ModuleRegistry.defaultLayout();
    }

    function setDraft(tiles) {
        if (editing)
            draft = LayoutMath.sanitize(LayoutMath.settle(tiles));

    }

    // At the first free cell.
    function add(id) {
        if (!LayoutMath.contains(tiles, id))
            setDraft(tiles.concat([ModuleRegistry.defaultSize(id)]));

    }

    function remove(index) {
        setDraft(LayoutMath.without(tiles, index));
    }

    // ---- With the keyboard ----

    // The tiles are made anew with every change. This one gets the focus back.
    property string focusedId: ""

    signal said(string text)

    function placeOf(id) {
        return LayoutMath.pack(tiles).tiles[id];
    }

    function moveBy(index, cols, rows) {
        const id = tiles[index].id;
        focusedId = id;
        setDraft(LayoutMath.moveBy(tiles, index, cols, rows));
        const place = placeOf(id);
        said(i18n("Column %1, row %2", place.col + 1, place.row + 1));
    }

    function growBy(index, cols, rows) {
        const id = tiles[index].id;
        const size = placeOf(id);
        focusedId = id;
        setDraft(LayoutMath.resize(tiles, index, size.w + cols, size.h + rows));
        const place = placeOf(id);
        said(i18n("%1 wide, %2 high", place.w, place.h));
    }

    // The next one gets the focus.
    function hide(index) {
        const order = LayoutMath.inReadingOrder(tiles);
        const at = order.findIndex((tile) => tile.index === index);
        focusedId = (order[at + 1] ?? order[at - 1])?.id ?? "";
        const name = names[tiles[index].id];
        remove(index);
        said(i18n("%1 is hidden", name));
    }

    function show(id) {
        focusedId = id;
        add(id);
    }
}
