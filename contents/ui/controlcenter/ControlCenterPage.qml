import QtQuick
import ".."
import "../theme"
import "LayoutMath.js" as LayoutMath
import "ModuleRegistry.js" as ModuleRegistry

// The control center: a grid of tiles that can be rearranged. While that is done they look as
// always, with a bar below them.
Item {
    id: page

    required property var app
    readonly property ControlLayout layout: app.layout
    readonly property TileDrag drag: app.tileDrag

    // Whether this one is on screen. While the island goes from one window to another, there are
    // two, and both have to look the same.
    property bool leading: true

    Component.onCompleted: {
        drag.page = page;
        takeTiles();
        Qt.callLater(goTo, app.wantedTile);
        app.wantedTile = "";
    }

    // Where it was, or at once to the tile that is wanted.
    function goTo(id) {
        const end = Math.max(0, gridView.contentHeight - gridView.height);
        const place = grid.places[id];
        gridView.contentY = Math.min(end, place ? place.row * grid.pitch : app.controlCenterScroll);
        settled = true;
    }

    property bool settled: false

    Connections {
        function onControlCenterScrollChanged() {
            if (!page.leading && page.settled)
                gridView.contentY = page.app.controlCenterScroll;

        }

        target: page.app
    }
    Component.onDestruction: {
        if (drag.page === page)
            drag.page = null;

    }

    // Moves the grid so that this tile is in view. Returns whether it is there.
    function showTile(id) {
        const place = grid.places[id];
        if (!place)
            return false;

        const end = Math.max(0, gridView.contentHeight - gridView.height);
        scroll.to = Math.min(end, place.row * grid.pitch);
        scroll.restart();
        return true;
    }

    // Nothing glides: the tiles can't be seen just now.
    property bool still: false

    // Another preset takes the place of the tiles: they fade out and the new ones in.
    SequentialAnimation {
        id: presetSwap

        property int index: -1

        function begin(wanted) {
            if (page.layout.chosenPreset === wanted)
                return ;

            index = wanted;
            restart();
        }

        NumberAnimation {
            target: grid
            property: "opacity"
            to: 0
            duration: Theme.fadeOutDuration
        }

        ScriptAction {
            script: {
                gridView.contentY = 0;
                page.still = true;
                page.layout.usePreset(presetSwap.index);
                page.still = false;
            }
        }

        NumberAnimation {
            target: grid
            property: "opacity"
            to: 1
            duration: Theme.fadeInDuration
        }
    }

    NumberAnimation {
        id: scroll

        target: gridView
        property: "contentY"
        duration: Theme.slideDuration
        easing.type: Easing.InOutCubic
    }

    // The buttons for editing go away, so the focus needs a new place.
    function leave(byKeyboard, how) {
        layout.focusesButton = byKeyboard;
        how();
    }

    // Brings what the keyboard has reached into view. Never pulls anything away from under the
    // pointer, so a click doesn't move it.
    function reveal() {
        const item = Window.window?.activeFocusItem ?? null;
        let parent = item;
        while (parent && parent !== grid)
            parent = parent.parent;

        if (!parent || item === grid)
            return ;

        const at = pointer.point.position;
        if (pointer.hovered && item.contains(item.mapFromItem(page, at.x, at.y)))
            return ;

        const top = item.mapToItem(grid, 0, 0).y - Theme.gap;
        // Clear of the shade at the bottom.
        const bottom = top + item.height + Theme.px(28);
        const end = gridView.contentHeight - gridView.height;
        if (top < gridView.contentY || bottom - top > gridView.height)
            gridView.contentY = Math.max(0, Math.min(end, top));
        else if (bottom > gridView.contentY + gridView.height)
            gridView.contentY = Math.max(0, Math.min(end, bottom - gridView.height));

    }

    Connections {
        function onActiveFocusItemChanged() {
            // Later, when new tiles have their place.
            Qt.callLater(page.reveal);
        }

        target: page.Window.window
    }

    HoverHandler {
        id: pointer
    }

    // A click between the tiles closes the island. While they are edited, it only puts away what is
    // open besides them.
    MouseArea {
        anchors.fill: parent
        enabled: page.layout.editing
        onClicked: {
            page.layout.chosenId = "";
            page.layout.panel = "";
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onClicked: page.openMenu(null)
    }

    MouseArea {
        visible: buttons.visible
        anchors.fill: buttons
        anchors.margins: -Theme.px(6)
    }

    readonly property real editPresence: layout.editPresence

    // Without a heading, the tiles start right at the top.
    readonly property bool titled: layout.titled

    // The menu of a right click: what the small buttons of the tile do, and editing.
    function openMenu(card) {
        if (layout.editing)
            return ;

        if (card?.tile.item?.openMenu) {
            card.tile.item.openMenu();
            return ;
        }
        tileMenu.actions = card?.tile.actions ?? [];
        tileMenu.moduleId = card?.moduleId ?? "";
        tileMenu.popup();
    }

    TileMenu {
        id: tileMenu

        app: page.app
        onHideWanted: (id) => page.hideTile(id)
    }

    component Heading: PlasmaLabel {
        x: Theme.px(20)
        y: Theme.px(12)
        height: Theme.px(36)
        visible: opacity > 0
        color: Theme.text
        font.pixelSize: Theme.fontLarge
        font.weight: Font.DemiBold
        verticalAlignment: Text.AlignVCenter
    }

    Heading {
        id: heading

        text: i18n("Control center")
        opacity: page.titled ? Math.max(0, 1 - 2 * page.editPresence) : 0
    }

    Heading {
        text: i18n("Edit tiles")
        // The page for adding tiles has a heading of its own.
        opacity: page.titled ? Math.max(0, 2 * page.editPresence - 1) * (1 - gallery.presence) : 0
    }

    Row {
        id: buttons

        // As soon as it is there, and again when the page goes on in another window.
        function takeFocus() {
            if (!page.layout.editing && page.layout.focusesButton && page.leading)
                (page.titled ? pencil : editButton).forceActiveFocus();

        }

        function lostFocus() {
            if (page.leading && page.Window.active)
                page.layout.focusesButton = false;

        }

        Component.onCompleted: Qt.callLater(takeFocus)
        opacity: page.titled ? Math.max(0, 1 - 2 * page.editPresence) : 0
        visible: opacity > 0
        anchors.right: parent.right
        anchors.rightMargin: Theme.padding
        anchors.verticalCenter: heading.verticalCenter
        spacing: Theme.px(6)

        // The tile may be further down.
        IslandButton {
            readonly property int unread: page.app.turns.unread + page.app.turns.pinned.length

            visible: unread > 0 && grid.places["notifications"] !== undefined
            glyph: "bell"
            bare: true
            tooltipText: i18np("%1 new notification", "%1 new notifications", unread)
            onClicked: page.showTile("notifications")

            Rectangle {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Theme.px(5)
                width: Theme.px(7)
                height: width
                radius: width / 2
                color: Theme.sand
            }
        }

        IslandButton {
            visible: page.layout.undoable
            glyph: "reset"
            bare: true
            tooltipText: i18n("Undo")
            onClicked: page.layout.undo()
        }

        IslandButton {
            id: pencil

            enabled: !page.layout.editing
            glyph: "pencil"
            bare: true
            tooltipText: i18n("Edit tiles")
            onClicked: page.edit(focusedByKeyboard)
            onActiveFocusChanged: {
                if (!activeFocus)
                    buttons.lostFocus();

            }
        }
    }

    Connections {
        function onEditingChanged() {
            Qt.callLater(buttons.takeFocus);
            Qt.callLater(page.focusWanted);
        }

        target: page.layout
    }

    onLeadingChanged: {
        Qt.callLater(buttons.takeFocus);
        Qt.callLater(regainFocus);
    }

    // The island has gone on in another window, for example because it got higher. The keyboard is
    // where it was.
    function regainFocus() {
        const at = layout.focusPlace;
        if (!leading || !layout.editing || at === "")
            return ;

        if (at.startsWith("bar:"))
            bar.focusOn(at.slice(4));
        else
            cardOf(at)?.forceActiveFocus();
    }

    // The name of a tile, or of a button in the bar with "bar:" before it. Not when it is lost
    // because another window takes over.
    function noteFocus(place, focused) {
        if (!leading || !Window.active)
            return ;

        if (focused)
            layout.focusPlace = place;
        else if (layout.focusPlace === place)
            layout.focusPlace = "";

    }

    function edit(byKeyboard) {
        layout.beginEdit(byKeyboard ? LayoutMath.inReadingOrder(layout.tiles)[0]?.id ?? "" : "");
    }

    // ---- The tiles, by their names ----

    // They stay the same items while they are arranged, and only get another place.
    ListModel {
        id: ids
    }

    function takeTiles() {
        const wanted = LayoutMath.inReadingOrder(drag.previewTiles).map((tile) => tile.id);
        for (let i = ids.count - 1; i >= 0; --i) {
            if (!wanted.includes(ids.get(i).moduleId))
                ids.remove(i);

        }
        const there = [];
        for (let i = 0; i < ids.count; ++i)
            there.push(ids.get(i).moduleId);
        wanted.filter((id) => !there.includes(id)).forEach((id) => {
            ids.append({
                "moduleId": id
            });
            there.push(id);
        });
        // The Tab key goes through them in this order. Not while one of them is held.
        if (!drag.busy) {
            wanted.forEach((id, i) => {
                const at = there.indexOf(id);
                if (at === i)
                    return ;

                ids.move(at, i, 1);
                there.splice(i, 0, there.splice(at, 1)[0]);
            });
        }
        focusWanted();
    }

    Connections {
        function onPreviewTilesChanged() {
            page.takeTiles();
        }

        target: page.drag
    }

    function cardOf(id) {
        for (let i = 0; i < cards.count; ++i) {
            const card = cards.itemAt(i);
            if (card && card.moduleId === id)
                return card;

        }
        return null;
    }

    function focusWanted() {
        if (layout.focusedId === "" || !page.leading || !layout.editing)
            return ;

        const card = cardOf(layout.focusedId);
        if (!card)
            return ;

        layout.focusedId = "";
        card.forceActiveFocus();
    }

    // It fades first.
    function hideTile(id) {
        const card = cardOf(id);
        if (!card || card.leaving)
            return ;

        const focused = card.activeFocus;
        const go = () => {
            const next = page.layout.hide(id);
            // The last one can't be hidden.
            const left = page.cardOf(id);
            if (left)
                left.leaving = false;
            else if (focused)
                page.cardOf(next)?.forceActiveFocus();
        };
        if (!Theme.animated) {
            go();
            return ;
        }
        card.leaving = true;
        goodbye.then.push(go);
        goodbye.restart();
    }

    Timer {
        id: goodbye

        property var then: []

        interval: Theme.fadeOutDuration
        onTriggered: {
            const all = then;
            then = [];
            all.forEach((go) => go());
        }
    }

    // From the page for adding them.
    function addTile(id, byKeyboard) {
        if (byKeyboard)
            layout.focusedId = id;

        layout.add(id);
        if (!byKeyboard)
            layout.chosenId = id;

        Qt.callLater(showTile, id);
    }

    // From one tile to the next, and at the end to the bar.
    function passFrom(card, forward) {
        for (let i = 0; i < cards.count; ++i) {
            if (cards.itemAt(i) !== card)
                continue;

            const next = cards.itemAt(i + (forward ? 1 : -1));
            if (next)
                next.forceActiveFocus();
            else if (forward && layout.panel === "presets")
                presetList.takeFocus();
            else
                bar.takeFocus(forward);
            return ;
        }
    }

    readonly property int aside: Theme.px(8)

    // Over the tiles while they are edited. With a touchpad it follows the fingers.
    function scrollWith(wheel) {
        const end = Math.max(0, gridView.contentHeight - gridView.height);
        if (wheel.pixelDelta.y !== 0) {
            scroll.stop();
            gridView.contentY = Math.max(0, Math.min(end, gridView.contentY - wheel.pixelDelta.y));
            return ;
        }
        const from = scroll.running ? scroll.to : gridView.contentY;
        scroll.to = Math.max(0, Math.min(end, from - wheel.angleDelta.y / 120 * 1.5 * grid.pitch));
        scroll.restart();
    }

    function inGrid(item, x, y) {
        return grid.mapFromItem(item, x, y);
    }

    function pickUpNew(id, x, y) {
        const size = ModuleRegistry.defaultSize(id);
        // In this order: that page stays there for as long as something is held.
        drag.pickUp(id, x, y, drag.pixels(size.w) / 2, drag.pixels(size.h) / 2);
        layout.panel = "";
    }

    // Near the upper or the lower edge, the grid moves along under what is held.
    Timer {
        readonly property real at: page.drag.pointerY - gridView.contentY
        readonly property real reach: Theme.px(44)
        readonly property real byPointer: at < reach ? (at - reach) / reach : at > gridView.height - reach ? (at - gridView.height + reach) / reach : 0
        // A large tile gets there long before the pointer does.
        readonly property real top: page.drag.heldY - gridView.contentY
        readonly property real beyond: page.drag.heldId === "" ? 0 : page.drag.way < 0 ? Math.min(0, top) : page.drag.way > 0 ? Math.max(0, top + page.drag.heldHeight - gridView.height) : 0
        readonly property real pace: Math.max(-1, Math.min(1, byPointer !== 0 ? byPointer : beyond / reach))

        interval: 16
        repeat: true
        running: page.leading && page.drag.busy && pace !== 0
        onTriggered: {
            const end = Math.max(0, gridView.contentHeight - gridView.height);
            const to = Math.max(0, Math.min(end, gridView.contentY + pace * Theme.px(9)));
            const way = to - gridView.contentY;
            if (way === 0)
                return ;

            gridView.contentY = to;
            if (page.drag.heldId !== "")
                page.drag.carry(page.drag.pointerX, page.drag.pointerY + way);
            else
                page.drag.pull(page.drag.pointerX, page.drag.pointerY + way);
        }
    }

    Shortcut {
        sequences: [StandardKey.Undo]
        enabled: page.leading && page.layout.editing && page.layout.undoable
        onActivated: page.layout.undo()
    }

    Flickable {
        id: gridView

        onContentYChanged: {
            if (page.leading && page.settled) {
                page.app.controlCenterScroll = contentY;
                page.app.scrolledAt = Date.now();
            }
        }
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        // The bar takes the place of the button that ends the page, once that has gone.
        anchors.bottom: !page.barred ? parent.bottom : tray.presence === 1 ? tray.top : bar.top
        // Wider than the tiles, so that one that is held isn't cut off.
        anchors.leftMargin: Theme.padding - page.aside
        anchors.rightMargin: Theme.padding - page.aside
        anchors.topMargin: page.titled ? page.layout.headHeight : Theme.padding
        anchors.bottomMargin: page.barred ? Theme.gap : Theme.padding
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        interactive: !page.drag.busy
        contentWidth: width
        contentHeight: grid.height + (page.titled || page.barred ? 0 : Theme.gap + editButton.height)
        // Behind the page for adding tiles.
        opacity: 1 - gallery.presence
        visible: opacity > 0

        Item {
            id: grid

            readonly property real pitch: page.drag.pitch
            // Where each tile is now, by its name.
            readonly property var places: {
                const all = {};
                page.drag.previewTiles.forEach((tile) => all[tile.id] = tile);
                return all;
            }
            readonly property int rows: page.drag.previewTiles.reduce((most, tile) => Math.max(most, tile.row + tile.h), 0)
            // It doesn't get shorter while something is held, or it would slip away from the pointer.
            property int keptRows: 0

            x: page.aside
            width: page.layout.gridWidth
            height: Math.max(rows, page.drag.busy ? keptRows : 0) * pitch - page.layout.gap

            Connections {
                function onBusyChanged() {
                    grid.keptRows = page.drag.busy ? grid.rows : 0;
                }

                target: page.drag
            }

            DropPreview {
                readonly property var place: grid.places[page.drag.heldId || page.drag.resizedId]

                visible: page.drag.busy && place !== undefined
                x: (place?.col ?? 0) * grid.pitch
                y: (place?.row ?? 0) * grid.pitch
                width: (place?.w ?? 1) * grid.pitch - page.layout.gap
                height: (place?.h ?? 1) * grid.pitch - page.layout.gap
            }

            Repeater {
                id: cards

                model: ids

                delegate: ModuleCard {
                    id: card

                    readonly property var known: grid.places[moduleId]

                    // It keeps the last one while it goes.
                    onKnownChanged: {
                        if (known)
                            place = known;

                    }
                    Component.onCompleted: place = known ?? place
                    app: page.app
                    still: page.still
                    appears: page.settled && !page.still
                    onMenuWanted: page.openMenu(card)
                    onHideWanted: page.hideTile(moduleId)
                    onPassed: (forward) => page.passFrom(card, forward)
                    onActiveFocusChanged: page.noteFocus(moduleId, activeFocus)
                    onWheeled: (wheel) => page.scrollWith(wheel)
                }
            }

            SizeStrip {
                id: strip

                readonly property real spare: Theme.px(6)
                readonly property real below: ((place?.row ?? 0) + (place?.h ?? 1)) * grid.pitch - page.layout.gap + spare
                readonly property real above: (place?.row ?? 0) * grid.pitch - height - spare
                readonly property real lowest: gridView.contentY + gridView.height - height

                app: page.app
                z: 3
                enabled: opacity === 1
                opacity: wanted !== "" && !page.drag.busy && page.layout.panel === "" && page.layout.editing ? 1 : 0
                visible: opacity > 0
                x: Math.max(0, Math.min(grid.width - width, ((place?.col ?? 0) + (place?.w ?? 1) / 2) * grid.pitch - page.layout.gap / 2 - width / 2))
                // Below it, above it, or in it if there is no room for either.
                y: below <= lowest ? below : above >= gridView.contentY ? above : Math.max(gridView.contentY, lowest - spare)

                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.quickDuration
                    }
                }
            }
        }

        // Where the last tile ends, so that it is out of the way. The Tab key gets here last, too.
        Row {
            visible: !page.titled && opacity > 0
            enabled: !page.layout.editing
            opacity: Math.max(0, 1 - 2 * page.editPresence)
            anchors.horizontalCenter: parent.horizontalCenter
            y: grid.height + Theme.gap
            spacing: Theme.px(6)

            TextButton {
                id: editButton

                text: i18n("Edit tiles")
                onClicked: page.edit(focusedByKeyboard)
                onActiveFocusChanged: {
                    if (!activeFocus)
                        buttons.lostFocus();

                }
            }

            // A tile has been hidden by its menu, for example.
            TextButton {
                visible: page.layout.undoable
                glyph: "reset"
                text: i18n("Undo")
                onClicked: page.layout.undo()
            }
        }
    }

    // There is more above, or below.
    Shade {
        anchors.top: gridView.top
        rotation: 180
        opacity: gridView.contentY > 0.5 && gallery.presence === 0 ? 1 : 0
    }

    Shade {
        anchors.bottom: gridView.bottom
        opacity: gridView.atYEnd || gallery.presence > 0 ? 0 : 1
    }

    component Shade: Rectangle {
        anchors.left: gridView.left
        anchors.right: gridView.right
        height: Theme.px(28)
        visible: opacity > 0

        gradient: Gradient {
            GradientStop {
                position: 0
                color: Qt.alpha(Theme.island, 0)
            }

            GradientStop {
                position: 1
                color: Theme.island
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    // New notifications, further down than one can see. With a heading, the bell in it says so.
    TextButton {
        id: newsBelow

        readonly property int unread: page.app.turns.unread + page.app.turns.pinned.length
        readonly property var place: grid.places["notifications"]
        readonly property bool wanted: !page.titled && !page.layout.editing && unread > 0 && place !== undefined && place.row * grid.pitch > gridView.contentY + gridView.height - Theme.px(60)

        glyph: "down"
        text: i18np("%1 new notification", "%1 new notifications", unread)
        opacity: wanted ? 1 : 0
        visible: opacity > 0
        enabled: wanted
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: gridView.bottom
        anchors.bottomMargin: Theme.px(4)
        onClicked: page.showTile("notifications")

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    // ---- While the tiles are edited ----

    // The bar is there, and what was in its place has gone.
    readonly property bool barred: editPresence === 1

    EditBar {
        id: bar

        app: page.app
        visible: opacity > 0
        enabled: page.layout.editing
        opacity: Math.max(0, 2 * page.editPresence - 1)
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.padding
        height: Theme.buttonHeight
        onFocused: (name, focused) => page.noteFocus("bar:" + name, focused)
        onWentBack: {
            if (page.layout.panel === "add")
                gallery.takeFocus();
            else if (page.layout.panel === "presets")
                presetList.takeFocus();
            else
                cards.itemAt(cards.count - 1)?.forceActiveFocus();
        }
        onDone: (byKeyboard) => {
            page.layout.focusesButton = byKeyboard;
            page.layout.endEdit();
        }
    }

    // The presets, above the bar. The tiles above them show what they look like.
    Rectangle {
        id: tray

        property real presence: page.layout.panel === "presets" ? 1 : 0

        Behavior on presence {
            NumberAnimation {
                duration: Theme.fadeInDuration
                easing.type: Easing.OutCubic
            }
        }

        visible: presence > 0
        enabled: page.layout.panel === "presets"
        opacity: presence
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Theme.padding
        anchors.rightMargin: Theme.padding
        y: bar.y - Theme.gap - height + (1 - presence) * Theme.px(14)
        height: Theme.px(108)
        radius: Theme.radiusTile
        color: Theme.tile
        border.color: Theme.raisedHover
        border.width: 1

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
        }

        PresetList {
            id: presetList

            anchors.fill: parent
            anchors.margins: Theme.px(10)
            app: page.app
            onWanted: (index) => presetSwap.begin(index)
        }
    }

    TileGallery {
        id: gallery

        property real presence: page.layout.panel === "add" ? 1 : 0

        Behavior on presence {
            NumberAnimation {
                duration: Theme.fadeInDuration
            }
        }

        app: page.app
        owner: page
        open: page.layout.panel === "add"
        // Still there while a tile is pulled out of it, though nobody sees it.
        visible: presence > 0 || page.drag.busy
        enabled: open || page.drag.busy
        opacity: presence
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: Theme.padding
        anchors.bottom: bar.top
        anchors.leftMargin: Theme.padding
        anchors.rightMargin: Theme.padding
        anchors.bottomMargin: Theme.gap
        onOpenChanged: {
            if (open && page.leading && bar.focusInside)
                takeFocus();
            else if (!open && page.leading && activeFocus && page.layout.focusedId === "")
                bar.takeFocus();
        }
    }
}
