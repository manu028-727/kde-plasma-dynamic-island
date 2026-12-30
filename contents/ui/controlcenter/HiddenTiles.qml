import QtQuick
import ".."
import "../theme"

// The tray in edit mode with the tiles that are not in use. They are dragged from here into
// the grid, or clicked to go to the first free place, and dropped here to hide them.
Rectangle {
    id: tray

    required property var app
    readonly property TileDrag drag: app.tileDrag
    // The tray must not scroll away under a tile that is being pulled out.
    property bool pressed: false
    readonly property var hidden: app.layout.modules.filter((module) => !app.layout.tiles.some((tile) => tile.id === module.id))

    radius: Theme.radiusTile
    color: drag.overPalette ? Qt.alpha(Theme.accent, 0.14) : Theme.tile
    border.color: Theme.accent
    border.width: drag.overPalette ? 1.5 : 0

    // A tile that is dragged can be dropped here, whatever is shown.
    readonly property string tab: drag.active ? "tiles" : app.layout.tray

    // To be shown in the grid.
    signal presetWanted(int index)

    Row {
        id: tabs

        x: Theme.px(10)
        y: Theme.px(9)
        spacing: Theme.px(4)

        TrayTab {
            text: i18n("Hidden tiles")
            chosen: tray.tab === "tiles"
            onClicked: tray.app.layout.tray = "tiles"
        }

        TrayTab {
            text: i18n("Presets")
            chosen: tray.tab === "presets"
            onClicked: tray.app.layout.tray = "presets"
        }
    }

    Caption {
        id: hint

        anchors.left: tabs.right
        anchors.leftMargin: Theme.px(10)
        anchors.right: parent.right
        anchors.rightMargin: Theme.tilePadding
        anchors.verticalCenter: tabs.verticalCenter
        words: tray.drag.overPalette ? i18n("Let go to hide this tile") : tray.tab === "presets" ? i18n("One click shows it, saving keeps it.") : tray.hidden.length > 0 ? i18n("Drag tiles in or out.") : i18n("Drop a tile here to hide it.")
        Accessible.ignored: false
        horizontalAlignment: Text.AlignRight
        color: tray.drag.overPalette ? Theme.text : Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }

    PresetList {
        anchors.fill: hiddenOnes
        app: tray.app
        opacity: tray.tab === "presets" ? 1 : 0
        visible: opacity > 0
        enabled: tray.tab === "presets"
        onWanted: (index) => tray.presetWanted(index)

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    Flickable {
        id: hiddenOnes

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: tabs.bottom
        anchors.bottom: parent.bottom
        anchors.margins: Theme.px(10)
        anchors.topMargin: Theme.px(8)
        opacity: tray.tab === "tiles" ? 1 : 0
        visible: opacity > 0
        enabled: tray.tab === "tiles"

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.quickDuration
            }
        }

        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: !tray.pressed && !tray.drag.busy
        contentWidth: width
        contentHeight: entries.height

        Flow {
            id: entries

            width: parent.width
            spacing: Theme.px(6)

            Repeater {
                model: tray.hidden

                delegate: Entry {
                }
            }
        }
    }

    component Entry: Rectangle {
        id: entry

        required property var modelData
        readonly property string moduleId: modelData.id
        readonly property bool fromPalette: true

        function add() {
            tray.app.layout.add(moduleId);
        }

        width: label.implicitWidth + Theme.px(44)
        height: Math.max(Theme.px(32), Theme.line(17) + Theme.px(10))
        radius: height / 2
        color: dragArea.pressed ? Theme.raisedPressed : dragArea.containsMouse ? Theme.raisedHover : Theme.raised
        border.color: Theme.accent
        border.width: dragArea.activeFocus ? 2 : 0
        opacity: tray.drag.active && tray.drag.source === entry ? 0.4 : 1

        Glyph {
            x: Theme.px(11)
            anchors.verticalCenter: parent.verticalCenter
            name: entry.modelData.glyph
            size: Theme.px(16)
            color: Theme.textSoft
        }

        PlasmaLabel {
            id: label

            x: Theme.px(33)
            height: parent.height
            Accessible.ignored: true
            text: tray.app.layout.names[entry.moduleId]
            color: Theme.text
            font.pixelSize: Theme.fontBody
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            id: dragArea

            property point start: Qt.point(0, 0)
            property bool moved: false

            anchors.fill: parent
            hoverEnabled: true
            activeFocusOnTab: true
            preventStealing: true
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            Accessible.role: Accessible.Button
            Accessible.name: tray.app.layout.names[entry.moduleId]
            Accessible.description: i18n("Hidden. Press Enter to show it.")
            Accessible.onPressAction: tray.app.layout.show(entry.moduleId)
            Keys.onSpacePressed: tray.app.layout.show(entry.moduleId)
            Keys.onReturnPressed: tray.app.layout.show(entry.moduleId)
            Keys.onEnterPressed: tray.app.layout.show(entry.moduleId)
            onPressed: (mouse) => {
                start = Qt.point(mouse.x, mouse.y);
                moved = false;
                tray.pressed = true;
            }
            onPositionChanged: (mouse) => {
                if (!pressed)
                    return ;

                if (!moved && Math.hypot(mouse.x - start.x, mouse.y - start.y) > 8) {
                    moved = true;
                    tray.drag.begin(entry, dragArea, mouse, Theme.px(56), 0, 0);
                }
                tray.drag.move(dragArea, mouse);
            }
            onReleased: (mouse) => {
                tray.pressed = false;
                if (moved)
                    tray.drag.drop(dragArea, mouse);

            }
            onClicked: {
                if (!moved)
                    entry.add();

            }
            onCanceled: {
                tray.pressed = false;
                tray.drag.reset();
            }
        }
    }
}
