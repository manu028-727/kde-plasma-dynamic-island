import QtQuick
import QtQuick.Layouts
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

    Component.onCompleted: drag.page = page
    Component.onDestruction: {
        if (drag.page === page)
            drag.page = null;

    }

    function contains(item, x, y) {
        return item.visible && item.contains(item.mapFromItem(drag.host, x, y));
    }

    // Called while a tile is dragged, with a point in the window.
    function dropTargetAt(x, y) {
        if (contains(editPalette, x, y))
            return { "palette": true };
        if (!contains(gridView, x, y))
            return null;

        const point = grid.mapFromItem(drag.host, x, y);
        const size = drag.draggedSize;
        const col = Math.max(0, Math.min(LayoutMath.COLUMNS - 1, Math.floor(point.x / grid.pitch) - Math.min(size.w - 1, drag.grabCol)));
        const row = Math.max(0, Math.floor(point.y / grid.pitch) - Math.min(size.h - 1, drag.grabRow));
        return col + size.w <= LayoutMath.COLUMNS ? { "col": col, "row": row } : { "refused": true };
    }

    RowLayout {
        id: header

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 34
        spacing: 8

        PlasmaLabel {
            Layout.fillWidth: true
            text: !page.layout.editing ? i18n("Control center") : page.layout.changed ? i18n("Edit control center *") : i18n("Edit control center")
            color: Theme.text
            font.pixelSize: Theme.fontHeading
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        PlasmaLabel {
            visible: page.layout.editing
            Layout.maximumWidth: 150
            text: page.layout.changed ? i18n("Unsaved") : i18n("Saved")
            color: page.layout.changed ? Theme.yellow : Theme.textMuted
            font.pixelSize: Theme.fontBody
            font.weight: Font.Bold
            elide: Text.ElideRight
        }

        IslandButton {
            visible: !page.layout.editing
            iconName: "document-edit"
            compact: true
            tooltipText: i18n("Edit layout")
            onClicked: page.layout.beginEdit()
        }

        IslandButton {
            visible: page.layout.editing
            iconName: "dialog-cancel"
            compact: true
            emphasized: page.layout.changed
            tooltipText: page.layout.changed ? i18n("Cancel changes") : i18n("Exit edit mode")
            onClicked: page.layout.cancelEdit()
        }

        IslandButton {
            visible: page.layout.editing
            iconName: "restore-defaults"
            compact: true
            tooltipText: i18n("Reset draft to default")
            onClicked: page.layout.resetToDefault()
        }

        IslandButton {
            visible: page.layout.editing
            iconName: "dialog-ok-apply"
            compact: true
            enabled: page.layout.changed
            emphasized: page.layout.changed
            tooltipText: page.layout.changed ? i18n("Save layout") : i18n("No changes")
            onClicked: page.layout.saveEdit()
        }
    }

    Flickable {
        id: gridView

        anchors.left: parent.left
        anchors.right: editPalette.visible ? editPalette.left : parent.right
        anchors.rightMargin: editPalette.visible ? 10 : 0
        anchors.top: header.bottom
        anchors.topMargin: Theme.gap
        anchors.bottom: parent.bottom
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
                iconName: page.drag.source ? ModuleRegistry.info(page.drag.source.moduleId).icon : ""
                refused: page.drag.dropRefused
            }

            Repeater {
                model: page.layout.tiles

                delegate: ModuleCard {
                    required property var modelData
                    required property int index
                    // The tile being dragged isn't in the preview.
                    readonly property var place: grid.packed.tiles[modelData.id] ?? { "col": 0, "row": 0, "w": 1, "h": 1 }

                    app: page.app
                    moduleId: modelData.id
                    moduleIndex: index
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

    EditPalette {
        id: editPalette

        visible: page.layout.editing
        anchors.right: parent.right
        anchors.top: gridView.top
        anchors.bottom: parent.bottom
        width: 150
        app: page.app
    }
}
