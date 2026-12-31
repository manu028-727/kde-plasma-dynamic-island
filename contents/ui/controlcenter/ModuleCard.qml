import QtQuick
import ".."
import "../theme"

// One tile. While the tiles are edited, it still shows what it always does, but nothing in it can
// be used: TileHandles.qml lies over it. It isn't switched off, or its icons would turn grey.
Item {
    id: card

    required property var app
    required property string moduleId
    readonly property var layout: app.layout
    readonly property TileDrag drag: app.tileDrag
    readonly property bool editing: layout.editing

    // Its place in the grid: { col, row, w, h }
    property var place: ({ "col": 0, "row": 0, "w": 1, "h": 1 })
    readonly property real pitch: drag.pitch
    readonly property size room: Qt.size(place.w * pitch - layout.gap, place.h * pitch - layout.gap)

    // It has been in its place before, so from now on it glides to another one.
    property bool settled: false
    // Not just now: nobody sees it.
    property bool still: false
    readonly property bool glides: settled && !still
    readonly property bool held: drag.heldId === moduleId
    readonly property bool resized: drag.resizedId === moduleId
    readonly property bool chosen: editing && layout.chosenId === moduleId
    // Its handles can be seen: under the pointer, or chosen with a finger.
    readonly property bool pointed: editing && !leaving && (resized || !drag.busy && (hover.hovered || chosen || activeFocus))
    property bool leaving: false

    readonly property alias tile: tile

    // A right click, or the menu key while something in the tile has the focus.
    signal menuWanted()
    signal hideWanted()
    signal passed(bool forward)
    signal wheeled(var wheel)

    Component.onCompleted: {
        Qt.callLater(() => settled = true);
        if (!appears || !Theme.animated)
            return ;

        there = 0;
        come(true);
    }

    Glider {
        id: xNow

        glides: card.glides
        rest: card.place.col * card.pitch
        held: card.resized ? card.drag.liveX : card.held ? card.drag.heldX : NaN
    }

    Glider {
        id: yNow

        glides: card.glides
        rest: card.place.row * card.pitch
        held: card.held ? card.drag.heldY : NaN
    }

    Glider {
        id: widthNow

        glides: card.glides
        rest: card.room.width
        held: card.resized ? card.drag.liveWidth : NaN
    }

    Glider {
        id: heightNow

        glides: card.glides
        rest: card.room.height
        held: card.resized ? card.drag.liveHeight : NaN
    }

    x: xNow.value
    y: yNow.value
    width: widthNow.value
    height: heightNow.value
    // Above the others, also on its way to its place.
    z: held || resized || lift.running || lifted > 0 ? 2 : pointed ? 1 : 0

    // It keeps that on its way back into the grid.
    property real heldScale: 1

    onHeldChanged: {
        if (held)
            heldScale = drag.heldScale;

    }

    // From 0, in the grid, to 1, in the hand.
    property real lifted: held ? 1 : 0

    Behavior on lifted {
        NumberAnimation {
            id: lift

            duration: Theme.slideDuration
            easing.type: Easing.OutCubic
        }
    }

    scale: 0.9 + 0.1 * there
    // Around the pointer.
    transform: Scale {
        readonly property real size: 1 + (card.heldScale - 1) * card.lifted

        origin.x: card.drag.grabX
        origin.y: card.drag.grabY
        xScale: size
        yScale: size
    }
    opacity: there

    // From 0 to 1 when it is new, and back when it goes. With the page it is there at once: that
    // may be made anew at any time, when the island goes on in another window.
    property bool appears: false
    property real there: 1

    function come(isComing) {
        coming.duration = isComing ? Theme.fadeInDuration : Theme.fadeOutDuration;
        coming.to = isComing ? 1 : 0;
        coming.restart();
    }

    onLeavingChanged: come(!leaving)

    NumberAnimation {
        id: coming

        target: card
        property: "there"
        easing.type: Easing.OutQuad
    }

    // ---- With the keyboard: arrow keys move it, with Shift they resize it ----

    // Already heard, when it gets the focus back after a step.
    property bool explained: false

    function press(event) {
        const cols = event.key === Qt.Key_Left ? -1 : event.key === Qt.Key_Right ? 1 : 0;
        const rows = event.key === Qt.Key_Up ? -1 : event.key === Qt.Key_Down ? 1 : 0;
        if (cols || rows) {
            explained = true;
            if (event.modifiers & Qt.ShiftModifier)
                layout.growBy(moduleId, cols, rows);
            else
                layout.moveBy(moduleId, cols, rows);
        } else if (event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace) {
            hideWanted();
        } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
            // Not to what is in it.
            passed(event.key === Qt.Key_Tab);
        } else {
            return ;
        }
        event.accepted = true;
    }

    activeFocusOnTab: editing
    Accessible.role: editing ? Accessible.Button : Accessible.NoRole
    Accessible.ignored: !editing
    Accessible.name: layout.names[moduleId]
    Accessible.description: explained ? "" : i18n("Arrow keys move it, Shift and arrow keys resize it, Delete hides it.")
    Keys.onPressed: (event) => {
        if (editing) {
            press(event);
        } else if (event.key === Qt.Key_Menu) {
            menuWanted();
            event.accepted = true;
        }
    }
    onActiveFocusChanged: {
        if (!activeFocus)
            explained = false;

    }

    HoverHandler {
        id: hover

        // To the middle of the gap, where the sign for hiding it reaches.
        margin: card.layout.gap / 2
        enabled: card.editing
    }

    // ---- What is seen ----

    // The tile for the user has a menu of its own.
    Connections {
        function onHideWanted() {
            card.hideWanted();
        }

        target: tile.item
        ignoreUnknownSignals: true
    }

    // While it is held, it is above the others.
    Rectangle {
        visible: card.lifted > 0
        anchors.fill: background
        anchors.topMargin: Theme.px(5) * card.lifted
        anchors.bottomMargin: -Theme.px(5) * card.lifted
        anchors.leftMargin: -Theme.px(2) * card.lifted
        anchors.rightMargin: -Theme.px(2) * card.lifted
        radius: background.radius + Theme.px(2)
        color: Qt.alpha("black", 0.5 * card.lifted)
    }

    Rectangle {
        id: background

        anchors.fill: parent
        radius: Math.min(Theme.radiusTile, width / 2, height / 2)
        color: Theme.tile
    }

    // While the tiles are edited. Below what is in the tile, or it would run across the number on
    // a small symbol.
    Rectangle {
        anchors.fill: parent
        visible: opacity > 0
        opacity: card.layout.editPresence
        radius: background.radius
        color: "transparent"
        border.color: card.held || card.resized || card.chosen || card.editing && card.activeFocus ? Theme.accent : card.pointed ? Theme.textFaint : Theme.raisedHover
        border.width: card.chosen || card.activeFocus || card.resized ? 2 : 1

        Behavior on border.color {
            ColorAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    // A click beside a button, or on one that is switched off, must not close the island.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton)
                card.menuWanted();

        }
    }

    // What is in it has the room that it will have, not the one that the pointer gives it just now.
    // With another size it may look quite different, so it fades from one to the other.
    Item {
        id: inside

        property size laid: Qt.size(0, 0)
        readonly property size wanted: card.room

        onWantedChanged: {
            if (!card.glides || !Theme.animated)
                laid = wanted;
            else
                reshape.restart();

        }
        Component.onCompleted: laid = wanted
        anchors.fill: parent
        clip: reshape.running || card.resized || widthNow.way.running || heightNow.way.running

        ModuleTile {
            id: tile

            x: card.drag.atLeft && card.resized ? parent.width - width : 0
            width: inside.laid.width
            height: inside.laid.height
            app: card.app
            moduleId: card.moduleId
        }

        SequentialAnimation {
            id: reshape

            NumberAnimation {
                target: tile
                property: "opacity"
                to: 0
                duration: 0.6 * Theme.fadeOutDuration
            }

            ScriptAction {
                script: inside.laid = card.room
            }

            NumberAnimation {
                target: tile
                property: "opacity"
                to: 1
                duration: Theme.fadeInDuration
                easing.type: Easing.OutQuad
            }
        }
    }

    Loader {
        anchors.fill: parent
        active: card.editing || card.layout.editPresence > 0
        enabled: card.editing
        opacity: card.layout.editPresence
        sourceComponent: TileHandles {
            owner: card
        }
    }
}
