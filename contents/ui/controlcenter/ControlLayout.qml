import QtQuick
import "../theme"
import "LayoutMath.js" as LayoutMath
import "ModuleRegistry.js" as ModuleRegistry
import "Presets.js" as Presets

// The tiles of the control center: the saved ones, or a draft of them while they are edited.
QtObject {
    id: layout

    property string savedText: ""
    readonly property var saved: LayoutMath.parse(savedText)
    property var draft: []
    property bool editing: false
    // From 0 to 1 while it changes to the edit mode, and back. Here, because the page may go on
    // in another window meanwhile, and its tiles are often made anew.
    property real editPresence: editing ? 1 : 0
    // The keyboard goes back to the button that started it.
    property bool focusesButton: false
    property bool startedByKeyboard: false

    // It has to grow for the hidden tiles.
    readonly property bool growsToEdit: wholeHeight < Theme.px(560)

    Behavior on editPresence {
        SequentialAnimation {
            // Until the larger window is there. That takes a moment, in which nothing moves.
            PauseAnimation {
                duration: layout.editing && layout.growsToEdit && Theme.animated ? 100 : 0
            }

            NumberAnimation {
                duration: Theme.fadeInDuration
            }
        }
    }

    // ---- How large that makes the control center ----

    // With its title above the tiles. Without it, there is a button below the last one.
    property bool titled: false
    readonly property int pageWidth: Theme.px(440)
    readonly property int headHeight: Theme.px(56)
    readonly property int cell: Math.max(1, Math.floor((pageWidth - 2 * Theme.padding - Theme.gap * (LayoutMath.COLUMNS - 1)) / LayoutMath.COLUMNS))
    readonly property int tilesHeight: LayoutMath.pack(saved).rows * (cell + Theme.gap) - Theme.gap
    readonly property int wholeHeight: (titled ? headHeight : Theme.padding) + tilesHeight + (titled ? 0 : Theme.gap + Theme.buttonHeight) + Theme.padding
    // While the tiles are edited, it keeps its size, or it would change under the pointer. There
    // has to be room for the hidden ones as well.
    readonly property int pageHeight: editing ? Math.max(wholeHeight, Theme.px(560)) : wholeHeight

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

    // focused: the tile that gets the keyboard, "" if it isn't used.
    function beginEdit(focused = "") {
        focusedId = focused;
        startedByKeyboard = focused !== "";
        tray = "tiles";
        draft = saved;
        editing = true;
    }

    function saveEdit() {
        naming = -1;
        if (changed)
            // The default isn't saved, so that it stays the default when that gets a better one.
            saveRequested(ModuleRegistry.isDefault(draft) ? "" : JSON.stringify(draft));

        editing = false;
    }

    function cancelEdit() {
        naming = -1;
        editing = false;
    }

    // With Esc.
    function giveUp() {
        focusesButton = startedByKeyboard;
        cancelEdit();
    }

    function resetToDefault() {
        draft = ModuleRegistry.defaultLayout();
    }

    // ---- Presets: layouts with a name ----

    // In the tray: the hidden "tiles", or the "presets".
    property string tray: "tiles"
    // Which of the own ones gets a new name, or -1.
    property int naming: -1
    property string presetsText: ""
    readonly property var ownPresets: Presets.parse(presetsText)
    readonly property var shippedNames: [i18nc("a layout of the control center", "Essentials"), i18nc("a layout of the control center", "Quick buttons"), i18nc("a layout of the control center", "Devices")]
    // First those that come with the island, then the own ones.
    readonly property var presets: ModuleRegistry.shippedLayouts().map((tiles, i) => ({
        "name": shippedNames[i],
        "tiles": tiles,
        "own": -1
    })).concat(ownPresets.map((preset, i) => ({
        "name": preset.name,
        "tiles": preset.tiles,
        "own": i
    })))
    readonly property int chosenPreset: presets.findIndex((preset) => Presets.same(preset.tiles, tiles))
    // The tiles as they are have a name already.
    readonly property bool isPreset: chosenPreset >= 0

    signal presetsSaveRequested(string text)

    function keepPresets(own) {
        presetsSaveRequested(Presets.serialize(own));
    }

    function usePreset(index) {
        focusedId = "";
        setDraft(presets[index].tiles);
        said(presets[index].name);
    }

    // The tiles as they are now, with a name that can be changed at once.
    function addPreset() {
        const name = Presets.freeName(i18n("My layout"), presets.map((preset) => preset.name));
        naming = ownPresets.length;
        keepPresets(ownPresets.concat({
            "name": name,
            "tiles": LayoutMath.settle(tiles)
        }));
    }

    function renamePreset(at, name) {
        const wanted = Presets.cleaned(name);
        if (wanted === "" || !ownPresets[at] || wanted === ownPresets[at].name)
            return ;

        const others = presets.filter((preset) => preset.own !== at).map((preset) => preset.name);
        keepPresets(Presets.changed(ownPresets, at, (preset) => ({
            "name": Presets.freeName(wanted, others),
            "tiles": preset.tiles
        })));
    }

    function replacePreset(at) {
        keepPresets(Presets.changed(ownPresets, at, (preset) => ({
            "name": preset.name,
            "tiles": LayoutMath.settle(tiles)
        })));
    }

    function removePreset(at) {
        const name = ownPresets[at]?.name ?? "";
        naming = -1;
        keepPresets(Presets.changed(ownPresets, at, () => null));
        said(i18nc("a preset", "%1 is removed", name));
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
