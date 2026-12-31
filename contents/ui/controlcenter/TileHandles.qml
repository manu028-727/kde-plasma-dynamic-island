import QtQuick
import ".."
import "../theme"

// What lies over a tile while the tiles are edited: it is held anywhere to move it, and at its
// edges to resize it. A click chooses it, for the ready-made sizes.
Item {
    id: handles

    // A ModuleCard. Not named as such: that file uses this one, and older versions of Qt can't load
    // two files that name each other.
    required property var owner
    readonly property TileDrag drag: owner.drag
    readonly property bool shown: owner.pointed
    // How far the edges reach into the tile, and out of it. A small one has to stay in reach.
    readonly property real within: Math.min(Theme.px(touched && owner.chosen ? 18 : 10), Math.min(width, height) * 0.18)
    // Tapped last, not clicked.
    property bool touched: false
    readonly property real beyond: Theme.gap / 2

    // Where the pointer is, in the grid.
    function inGrid(area, mouse) {
        return area.mapToItem(owner.parent, mouse.x, mouse.y);
    }

    MouseArea {
        id: body

        property point start: Qt.point(0, 0)
        property bool byFinger: false
        property bool carrying: false

        function pickUp() {
            const at = handles.inGrid(body, start);
            carrying = true;
            handles.drag.pickUp(handles.owner.moduleId, at.x, at.y, start.x, start.y);
        }

        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        hoverEnabled: true
        // A finger that moves at once scrolls. It has to rest on the tile for a moment to hold it.
        // Off before a press, see SlideArea.qml.
        preventStealing: pressed && (!byFinger || carrying)
        cursorShape: carrying ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        onPressed: (mouse) => {
            start = Qt.point(mouse.x, mouse.y);
            byFinger = mouse.source !== Qt.MouseEventNotSynthesized;
            handles.touched = byFinger;
            carrying = false;
            if (byFinger)
                rest.restart();

        }
        onPositionChanged: (mouse) => {
            if (!pressed)
                return ;

            const far = !(mouse.buttons & Qt.RightButton) && Math.hypot(mouse.x - start.x, mouse.y - start.y) > Theme.px(6);
            if (!carrying && far && byFinger)
                rest.stop();
            else if (!carrying && far)
                pickUp();

            if (carrying) {
                const at = handles.inGrid(body, mouse);
                handles.drag.carry(at.x, at.y);
            }
        }
        // Or it would reach the slider below.
        onWheel: (wheel) => handles.owner.wheeled(wheel)
        onReleased: {
            rest.stop();
            if (carrying)
                handles.drag.letGo();

        }
        onClicked: {
            if (!carrying)
                handles.owner.layout.chosenId = handles.owner.chosen ? "" : handles.owner.moduleId;

        }
        onCanceled: {
            rest.stop();
            if (carrying)
                handles.drag.reset();

            carrying = false;
        }

        Timer {
            id: rest

            interval: 260
            onTriggered: body.pickUp()
        }
    }

    // One edge or corner. The pointer says which way it goes.
    component Edge: MouseArea {
        id: edge

        property bool atLeft: false
        property bool atRight: false
        property bool atBottom: false

        hoverEnabled: true
        preventStealing: pressed || handles.owner.chosen
        onWheel: (wheel) => handles.owner.wheeled(wheel)
        cursorShape: atBottom && atRight ? Qt.SizeFDiagCursor : atBottom && atLeft ? Qt.SizeBDiagCursor : atBottom ? Qt.SizeVerCursor : Qt.SizeHorCursor
        onPressed: (mouse) => {
            // A finger may want to scroll. It taps the tile first.
            if (mouse.source !== Qt.MouseEventNotSynthesized && !handles.owner.chosen) {
                mouse.accepted = false;
                return ;
            }
            const at = handles.inGrid(edge, mouse);
            handles.drag.beginResize(handles.owner.moduleId, at.x, at.y, {
                "left": atLeft,
                "right": atRight,
                "bottom": atBottom
            });
        }
        onPositionChanged: (mouse) => {
            if (!pressed)
                return ;

            const at = handles.inGrid(edge, mouse);
            handles.drag.pull(at.x, at.y);
        }
        onReleased: handles.drag.endResize()
        onCanceled: handles.drag.reset()
    }

    Edge {
        id: leftEdge

        atLeft: true
        x: -handles.beyond
        width: handles.within + handles.beyond
        height: parent.height
    }

    Edge {
        id: rightEdge

        atRight: true
        x: parent.width - handles.within
        width: handles.within + handles.beyond
        height: parent.height
    }

    Edge {
        id: bottomEdge

        atBottom: true
        y: parent.height - handles.within
        width: parent.width
        height: handles.within + handles.beyond
    }

    Edge {
        id: leftCorner

        atLeft: true
        atBottom: true
        x: -handles.beyond
        y: parent.height - 1.6 * handles.within
        width: 1.6 * handles.within + handles.beyond
        height: width
    }

    Edge {
        id: rightCorner

        atRight: true
        atBottom: true
        x: parent.width - 1.6 * handles.within
        y: parent.height - 1.6 * handles.within
        width: 1.6 * handles.within + handles.beyond
        height: width
    }

    // The edge under the pointer, and always the corner, as a sign that it can be pulled.
    component Grip: Rectangle {
        property bool lit: false

        radius: Math.min(width, height) / 2
        color: Theme.text
        opacity: lit ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    Grip {
        lit: leftEdge.containsMouse && !handles.drag.busy || leftEdge.pressed
        x: -width / 2
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.px(4)
        height: Math.min(Theme.px(26), parent.height * 0.5)
    }

    Grip {
        lit: rightEdge.containsMouse && !handles.drag.busy || rightEdge.pressed
        x: parent.width - width / 2
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.px(4)
        height: Math.min(Theme.px(26), parent.height * 0.5)
    }

    Grip {
        lit: bottomEdge.containsMouse && !handles.drag.busy || bottomEdge.pressed
        y: parent.height - height / 2
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(Theme.px(26), parent.width * 0.5)
        height: Theme.px(4)
    }

    Glyph {
        readonly property bool lit: rightCorner.containsMouse || rightCorner.pressed

        x: parent.width - width + Theme.px(2)
        y: parent.height - height + Theme.px(2)
        visible: opacity > 0
        opacity: handles.shown && !leftCorner.pressed ? 1 : 0
        name: "corner"
        size: Math.min(Theme.px(22), parent.width * 0.5)
        weight: lit ? 4.5 : 3.2
        color: lit ? Theme.text : Theme.textMuted

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.quickDuration
            }
        }
    }

    // As it is right now, in cells.
    Rectangle {
        visible: handles.owner.resized
        // On the upper edge, so that one can see what is in the tile. In the first row in it.
        anchors.horizontalCenter: parent.horizontalCenter
        y: handles.owner.place.row === 0 ? Theme.px(4) : -height / 2
        width: cells.implicitWidth + Theme.px(18)
        height: Math.max(Theme.px(24), Theme.line(17) + Theme.px(8))
        radius: height / 2
        color: Theme.accent

        PlasmaLabel {
            id: cells

            anchors.centerIn: parent
            Accessible.ignored: true
            text: handles.owner.place.w + " × " + handles.owner.place.h
            color: Theme.ink
            font.pixelSize: Theme.fontBody
            font.weight: Font.Bold
        }
    }

    // Hides it.
    Rectangle {
        id: minus

        // On the round corner.
        x: -Theme.px(2)
        y: -Theme.px(2)
        width: Math.min(Theme.px(22), parent.width * 0.46)
        height: width
        radius: width / 2
        color: minusArea.pressed ? Theme.textMuted : minusArea.containsMouse ? Theme.coral : Theme.text
        border.color: Theme.island
        border.width: Theme.px(2)
        opacity: handles.shown && !handles.owner.resized ? 1 : 0
        visible: opacity > 0
        scale: 0.6 + 0.4 * opacity

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.quickDuration
            }
        }

        Glyph {
            anchors.centerIn: parent
            name: "minus"
            size: parent.width * 0.7
            weight: 3.4
            color: Theme.ink
        }

        MouseArea {
            id: minusArea

            anchors.fill: parent
            anchors.margins: -Theme.px(3)
            hoverEnabled: true
            Accessible.role: Accessible.Button
            Accessible.name: i18n("Hide this tile")
            Accessible.onPressAction: handles.owner.hideWanted()
            onClicked: handles.owner.hideWanted()
        }
    }
}
