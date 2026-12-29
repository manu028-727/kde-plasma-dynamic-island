import QtQuick
import ".."
import "../theme"
import "LayoutMath.js" as LayoutMath
import "ModuleRegistry.js" as ModuleRegistry

// The control center: a grid of tiles that can be rearranged.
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
        Qt.callLater(goTo, app.wantedTile);
        app.wantedTile = "";
    }

    // Where it was, or at once to the tile that is wanted.
    function goTo(id) {
        const end = Math.max(0, gridView.contentHeight - gridView.height);
        const place = grid.packed.tiles[id];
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

    function contains(item, x, y) {
        return item.visible && item.contains(item.mapFromItem(drag.host, x, y));
    }

    // Called while a tile is dragged, with a point in the window.
    function dropTargetAt(x, y) {
        if (contains(hiddenTiles, x, y))
            return { "palette": true };
        if (!contains(gridView, x, y))
            return null;

        const point = grid.mapFromItem(drag.host, x, y);
        const size = drag.draggedSize;
        const col = Math.max(0, Math.min(LayoutMath.COLUMNS - 1, Math.floor(point.x / grid.pitch) - Math.min(size.w - 1, drag.grabCol)));
        const row = Math.max(0, Math.floor(point.y / grid.pitch) - Math.min(size.h - 1, drag.grabRow));
        return col + size.w <= LayoutMath.COLUMNS ? { "col": col, "row": row } : { "refused": true };
    }

    // Moves the grid so that this tile is in view. Returns whether it is there.
    function showTile(id) {
        const place = grid.packed.tiles[id];
        if (!place)
            return false;

        const end = Math.max(0, gridView.contentHeight - gridView.height);
        scroll.to = Math.min(end, place.row * grid.pitch);
        scroll.restart();
        return true;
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
        how();
        buttons.focusPencil = byKeyboard;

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

    // A click between the tiles closes the island, but not while they are edited.
    MouseArea {
        anchors.fill: parent
        enabled: page.layout.editing
    }

    MouseArea {
        anchors.fill: buttons
        anchors.margins: -Theme.px(6)
    }

    // From 0 to 1 while it changes to the edit mode.
    property real editPresence: layout.editing ? 1 : 0

    Behavior on editPresence {
        NumberAnimation {
            duration: Theme.fadeInDuration
        }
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
        opacity: Math.max(0, 1 - 2 * page.editPresence)
    }

    Heading {
        text: i18n("Edit tiles")
        opacity: Math.max(0, 2 * page.editPresence - 1)
    }

    Row {
        id: buttons

        // Gone when they change places, halfway.
        readonly property bool editing: page.editPresence > 0.5
        // As it was, while they fade.
        property bool changed: false
        readonly property bool changedNow: page.layout.changed

        onChangedNowChanged: {
            if (page.layout.editing)
                changed = changedNow;

        }

        // As soon as it is there.
        property bool focusPencil: false

        onEditingChanged: {
            changed = changedNow;
            if (!editing && focusPencil)
                pencil.forceActiveFocus();

            focusPencil = false;
        }

        opacity: Math.abs(2 * page.editPresence - 1)
        anchors.right: parent.right
        anchors.rightMargin: Theme.padding
        anchors.verticalCenter: heading.verticalCenter
        spacing: Theme.px(6)

        PlasmaLabel {
            visible: buttons.editing && buttons.changed
            height: parent.height
            rightPadding: Theme.px(6)
            text: i18n("Not saved")
            color: Theme.sand
            font.pixelSize: Theme.fontBody
            verticalAlignment: Text.AlignVCenter
        }

        // The tile may be further down.
        IslandButton {
            readonly property int unread: page.app.turns.unread + page.app.turns.pinned.length

            visible: !buttons.editing && unread > 0 && grid.packed.tiles["notifications"] !== undefined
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
            visible: buttons.editing
            glyph: "reset"
            tooltipText: i18n("Back to the default layout")
            onClicked: page.layout.resetToDefault()
        }

        IslandButton {
            visible: buttons.editing
            glyph: "close"
            tooltipText: buttons.changed ? i18n("Cancel changes") : i18n("Exit edit mode")
            onClicked: page.leave(focusedByKeyboard, () => page.layout.cancelEdit())
        }

        IslandButton {
            visible: buttons.editing
            glyph: "check"
            enabled: buttons.changed
            emphasized: buttons.changed
            tooltipText: buttons.changed ? i18n("Save layout") : i18n("No changes")
            onClicked: page.leave(focusedByKeyboard, () => page.layout.saveEdit())
        }

        IslandButton {
            id: pencil

            visible: !buttons.editing
            glyph: "pencil"
            bare: true
            tooltipText: i18n("Edit layout")
            onClicked: {
                const byKeyboard = focusedByKeyboard;
                page.layout.beginEdit();
                if (byKeyboard)
                    cards.itemAt(0)?.forceActiveFocus();

            }
        }
    }

    Flickable {
        id: gridView

        onContentYChanged: {
            if (page.leading && page.settled)
                page.app.controlCenterScroll = contentY;

        }
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: heading.bottom
        // Not before the tray covers what is below.
        anchors.bottom: page.layout.editing && hiddenTiles.opacity === 1 ? hiddenTiles.top : parent.bottom
        anchors.leftMargin: Theme.padding
        anchors.rightMargin: Theme.padding
        anchors.topMargin: Theme.px(8)
        anchors.bottomMargin: page.layout.editing && hiddenTiles.opacity === 1 ? Theme.gap : Theme.padding
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        interactive: !page.drag.busy
        contentWidth: width
        contentHeight: grid.height

        Item {
            id: grid

            readonly property int gap: Theme.gap
            readonly property real cell: Math.max(1, Math.floor((width - gap * (LayoutMath.COLUMNS - 1)) / LayoutMath.COLUMNS))
            readonly property real pitch: cell + gap
            readonly property var packed: LayoutMath.pack(page.drag.previewTiles)

            width: parent.width
            height: packed.rows * pitch - gap

            DropPreview {
                // At the right edge if the tile doesn't fit where the mouse is.
                readonly property var place: page.drag.dropRefused ? { "col": LayoutMath.COLUMNS - page.drag.draggedSize.w, "row": 0, "w": page.drag.draggedSize.w, "h": page.drag.draggedSize.h } : grid.packed.tiles[LayoutMath.PLACEHOLDER]

                visible: place !== undefined
                x: (place?.col ?? 0) * grid.pitch
                y: (place?.row ?? 0) * grid.pitch
                width: (place?.w ?? 1) * grid.pitch - grid.gap
                height: (place?.h ?? 1) * grid.pitch - grid.gap
                glyph: page.drag.source ? ModuleRegistry.info(page.drag.source.moduleId).glyph : ""
                refused: page.drag.dropRefused
            }

            Repeater {
                id: cards

                // In this order, the Tab key goes through them.
                model: LayoutMath.inReadingOrder(page.layout.tiles)

                delegate: ModuleCard {
                    required property var modelData
                    // The tile being dragged isn't in the preview.
                    readonly property var place: grid.packed.tiles[modelData.id] ?? { "col": 0, "row": 0, "w": 1, "h": 1 }

                    placed: grid.packed.tiles[modelData.id] !== undefined

                    app: page.app
                    moduleId: modelData.id
                    moduleIndex: modelData.index
                    moduleWidthUnits: modelData.w
                    moduleHeightUnits: modelData.h
                    gridPitch: grid.pitch
                    x: place.col * grid.pitch
                    y: place.row * grid.pitch
                    width: place.w * grid.pitch - grid.gap
                    height: place.h * grid.pitch - grid.gap
                }
            }
        }
    }

    // There is more below.
    Rectangle {
        anchors.left: gridView.left
        anchors.right: gridView.right
        anchors.bottom: gridView.bottom
        height: Theme.px(28)
        opacity: gridView.atYEnd ? 0 : 1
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

    HiddenTiles {
        id: hiddenTiles

        visible: opacity > 0
        opacity: page.layout.editing ? 1 : 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.padding
        height: Theme.px(122)
        app: page.app

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.fadeInDuration
            }
        }
    }
}
