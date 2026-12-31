import QtQuick
import "../theme"
import "Arrange.js" as Arrange
import "LayoutMath.js" as LayoutMath
import "ModuleRegistry.js" as ModuleRegistry
import "Presets.js" as Presets

// The tiles of the control center, and what can be done with them. Every change counts at once and
// is saved, and can be undone until the island closes.
QtObject {
    id: layout

    property string savedText: ""
    readonly property var saved: LayoutMath.settle(LayoutMath.parse(savedText))
    // While they are edited. What is saved comes back a moment later.
    property var draft: []
    property bool editing: false
    readonly property var tiles: editing ? draft : saved
    // From 0 to 1 while it changes to the edit mode, and back. Here, because the page may go on
    // in another window meanwhile, and its tiles are often made anew.
    property real editPresence: editing ? 1 : 0
    // The keyboard goes back to the button that started it.
    property bool focusesButton: false
    property bool startedByKeyboard: false

    Behavior on editPresence {
        SequentialAnimation {
            // Until the larger window is there. That takes a moment, in which nothing moves.
            PauseAnimation {
                duration: layout.editing && layout.pageHeight > layout.wholeHeight && Theme.animated ? 100 : 0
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
    readonly property int gap: Theme.gap
    readonly property int gridWidth: pageWidth - 2 * Theme.padding
    readonly property int cell: Math.max(1, Math.floor((gridWidth - gap * (LayoutMath.COLUMNS - 1)) / LayoutMath.COLUMNS))
    readonly property int tilesHeight: LayoutMath.pack(tiles).rows * (cell + gap) - gap
    readonly property int wholeHeight: (titled ? headHeight : Theme.padding) + tilesHeight + (titled ? 0 : gap + Theme.buttonHeight) + Theme.padding
    // While they are edited, the bar takes the place of that button. It may get higher then, but
    // not lower: that would move things under the pointer.
    readonly property int editHeight: Math.max(Theme.px(420), wholeHeight + (titled ? gap + Theme.buttonHeight : 0))
    property int keptHeight: 0
    readonly property int pageHeight: editing ? Math.max(editHeight, keptHeight) : wholeHeight

    onEditHeightChanged: {
        if (editing)
            keptHeight = Math.max(keptHeight, editHeight);

    }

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

    // What they do, on the page for adding them. In a few words.
    readonly property var descriptions: ({
        "userPower": i18n("Your name, and lock, sleep or shut down"),
        "volume": i18n("How loud it is, with mute"),
        "brightness": i18n("How bright the screen is"),
        "wifi": i18n("Only switches Wi-Fi on and off"),
        "wifiDevices": i18n("Your connections and VPNs, in a list"),
        "bluetooth": i18n("Only switches Bluetooth on and off"),
        "bluetoothDiscovery": i18n("Your devices, in a list to connect them"),
        "soundOutput": i18n("Where the sound comes out"),
        "appVolumes": i18n("A slider for each application"),
        "microphone": i18n("How loud you are, with mute"),
        "doNotDisturb": i18n("No notifications for a while"),
        "notifications": i18n("What has come in, until you dismiss it"),
        "batteryStatus": i18n("Whether it charges, with a ring"),
        "batteryPercent": i18n("How full it is and how long it lasts"),
        "powerMode": i18n("Save power, or go faster"),
        "appearanceMode": i18n("Changes between light and dark"),
        "theme": i18n("Opens the themes of Plasma"),
        "media": i18n("What is playing, with its buttons"),
        "kdeConnect": i18n("Your phone and other devices"),
        "focusTimer": i18n("Work and breaks in turn"),
        "plainTimer": i18n("Any time, with a sound at the end"),
        "settings": i18n("Opens the pages of System Settings")
    })
    readonly property var groups: [
        {
            "id": "sound",
            "name": i18nc("a group of tiles", "Sound")
        },
        {
            "id": "devices",
            "name": i18nc("a group of tiles", "Network and devices")
        },
        {
            "id": "system",
            "name": i18nc("a group of tiles", "System")
        },
        {
            "id": "time",
            "name": i18nc("a group of tiles", "Time")
        }
    ]
    // Those that are not in the grid.
    readonly property var hidden: modules.filter((module) => !LayoutMath.contains(tiles, module.id))

    signal saveRequested(string text)

    // ---- Editing ----

    // What is open besides the tiles: "add", "presets", or "" for nothing.
    property string panel: ""
    // The one with the ready-made sizes next to it.
    property string chosenId: ""
    // As they were before each change, the last one at the end.
    property var history: []
    readonly property bool undoable: history.length > 0

    // focused: the tile that gets the keyboard, "" if it isn't used.
    function beginEdit(focused = "") {
        if (editing)
            return ;

        startedByKeyboard = focused !== "";
        panel = "";
        chosenId = "";
        keptHeight = 0;
        draft = saved;
        editing = true;
        keptHeight = editHeight;
        focusedId = focused;
    }

    // From the menu of a tile: its sizes are there at once.
    function beginResizing(id) {
        beginEdit();
        chosenId = id;
    }

    function endEdit() {
        naming = -1;
        panel = "";
        chosenId = "";
        focusPlace = "";
        editing = false;
    }

    // With Esc: one thing after the other.
    function goBack() {
        if (panel !== "") {
            panel = "";
        } else if (chosenId !== "") {
            chosenId = "";
        } else {
            focusesButton = startedByKeyboard;
            endEdit();
        }
    }

    // The island has closed. What was there before is no longer of interest.
    function forget() {
        history = [];
    }

    // Every change goes through here. changedId: the tile that it is about.
    function change(next, changedId = "") {
        if (LayoutMath.samePlaces(next, tiles))
            return false;

        history = history.concat([tiles]).slice(-60);
        keep(next);
        if (!LayoutMath.contains(next, chosenId))
            chosenId = "";

        return true;
    }

    // The default isn't saved, so that it stays the default when that gets a better one.
    function keep(next) {
        draft = next;
        saveRequested(ModuleRegistry.isDefault(next) ? "" : JSON.stringify(next));
    }

    function undo() {
        if (!undoable)
            return ;

        const before = history[history.length - 1];
        history = history.slice(0, -1);
        chosenId = "";
        keep(before);
        said(i18n("Undone"));
    }

    // ---- Presets: layouts with a name ----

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
        change(LayoutMath.settle(presets[index].tiles));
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

    // ---- One tile ----

    // At the first gap that is large enough.
    function add(id) {
        if (LayoutMath.contains(tiles, id))
            return ;

        change(Arrange.add(tiles, ModuleRegistry.defaultSize(id)));
        panel = "";
        said(i18n("%1 is shown", names[id]));
    }

    function hide(id) {
        const order = LayoutMath.inReadingOrder(tiles).map((tile) => tile.id);
        const at = order.indexOf(id);
        // The next one gets the keyboard.
        const next = order[at + 1] ?? order[at - 1] ?? "";
        if (change(Arrange.remove(tiles, id)))
            said(i18n("%1 is hidden", names[id]));

        return next;
    }

    function setSize(id, w, h) {
        change(Arrange.resize(tiles, id, {
            "w": w,
            "h": h
        }), id);
    }

    // ---- With the keyboard ----

    // This one gets the focus as soon as it is there.
    property string focusedId: ""
    // Where the keyboard is, see ControlCenterPage.qml.
    property string focusPlace: ""

    signal said(string text)

    function placeOf(id) {
        return tiles.find((tile) => tile.id === id);
    }

    function moveBy(id, cols, rows) {
        change(Arrange.step(tiles, id, cols, rows), id);
        const place = placeOf(id);
        said(i18n("Column %1, row %2", place.col + 1, place.row + 1));
    }

    function growBy(id, cols, rows) {
        const size = placeOf(id);
        setSize(id, size.w + cols, size.h + rows);
        const place = placeOf(id);
        said(i18n("%1 wide, %2 high", place.w, place.h));
    }
}
