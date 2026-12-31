import QtQuick
import ".."
import "../theme"

// The tiles that are not in use, with what each of them does. A click puts one into the first gap.
// It can also be pulled out from here: then this page goes, and it is held above the grid.
Item {
    id: gallery

    required property var app
    // The page around it, which knows where the grid is.
    required property var owner
    readonly property ControlLayout layout: app.layout
    readonly property TileDrag drag: app.tileDrag
    property bool open: false

    // The first one gets the keyboard.
    function takeFocus() {
        for (let i = 0; i < groups.count; ++i) {
            const first = groups.itemAt(i)?.first ?? null;
            if (first) {
                first.forceActiveFocus();
                return ;
            }
        }
        back.forceActiveFocus();
    }

    // Nothing below it can be used.
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons
        onWheel: (wheel) => wheel.accepted = true
    }

    IslandButton {
        id: back

        glyph: "back"
        bare: true
        tooltipText: i18n("Back")
        onClicked: gallery.layout.panel = ""
    }

    PlasmaLabel {
        anchors.left: back.right
        anchors.leftMargin: Theme.px(6)
        anchors.verticalCenter: back.verticalCenter
        text: i18n("Add tiles")
        color: Theme.text
        font.pixelSize: Theme.fontLarge
        font.weight: Font.DemiBold
    }

    PlasmaLabel {
        visible: gallery.layout.hidden.length === 0
        anchors.centerIn: parent
        width: parent.width - Theme.px(40)
        text: i18n("All tiles are in use.")
        color: Theme.textMuted
        font.pixelSize: Theme.fontBody
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
    }

    Flickable {
        id: view

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: back.bottom
        anchors.topMargin: Theme.px(6)
        anchors.bottom: parent.bottom
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: !gallery.drag.busy
        contentWidth: width
        contentHeight: sections.height

        // Brings what the keyboard has reached into view.
        function show(entry) {
            const top = entry.mapToItem(sections, 0, 0).y;
            contentY = Math.max(0, Math.min(Math.max(0, contentHeight - height), Math.max(top + entry.height - height, Math.min(contentY, top - Theme.px(24)))));
        }

        Column {
            id: sections

            width: parent.width
            spacing: Theme.px(10)

            Repeater {
                id: groups

                model: gallery.layout.groups

                Column {
                    id: section

                    required property var modelData
                    readonly property var tiles: gallery.layout.hidden.filter((module) => module.group === modelData.id)
                    readonly property var first: entries.count > 0 ? entries.itemAt(0) : null

                    visible: tiles.length > 0
                    width: sections.width
                    spacing: Theme.px(6)

                    PlasmaLabel {
                        x: Theme.px(4)
                        text: section.modelData.name
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontBody
                        font.weight: Font.DemiBold
                    }

                    Grid {
                        columns: 2
                        spacing: Theme.gap

                        Repeater {
                            id: entries

                            model: section.tiles

                            Entry {
                            }
                        }
                    }
                }
            }
        }
    }

    component Entry: MouseArea {
        id: entry

        required property var modelData
        readonly property string moduleId: modelData.id
        property point start: Qt.point(0, 0)
        property bool carrying: false
        property bool byFinger: false
        property bool byKeyboard: true

        function add() {
            gallery.owner.addTile(moduleId, activeFocus && byKeyboard);
        }

        // By its middle, in the size that it will have.
        function pickUp(mouse) {
            const at = gallery.owner.inGrid(entry, mouse.x, mouse.y);
            carrying = true;
            gallery.owner.pickUpNew(moduleId, at.x, at.y);
        }

        width: (sections.width - Theme.gap) / 2
        // The same for all of them, with room for two lines.
        height: Math.max(Theme.px(58), Theme.line(48) + Theme.px(12))
        hoverEnabled: true
        activeFocusOnTab: true
        preventStealing: pressed && (!byFinger || carrying)
        cursorShape: carrying ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        Accessible.role: Accessible.Button
        Accessible.name: gallery.layout.names[moduleId]
        Accessible.description: gallery.layout.descriptions[moduleId]
        Accessible.onPressAction: add()
        Keys.onSpacePressed: add()
        Keys.onReturnPressed: add()
        Keys.onEnterPressed: add()
        onActiveFocusChanged: {
            if (activeFocus)
                view.show(this);
            else
                byKeyboard = true;
        }
        onPressed: (mouse) => {
            byKeyboard = false;
            byFinger = mouse.source !== Qt.MouseEventNotSynthesized;
            start = Qt.point(mouse.x, mouse.y);
            carrying = false;
            if (byFinger)
                rest.restart();

        }
        onPositionChanged: (mouse) => {
            if (!pressed)
                return ;

            const far = Math.hypot(mouse.x - start.x, mouse.y - start.y) > Theme.px(8);
            if (!carrying && far && !byFinger)
                pickUp(mouse);
            else if (!carrying && far)
                rest.stop();

            if (carrying) {
                const at = gallery.owner.inGrid(entry, mouse.x, mouse.y);
                gallery.drag.carry(at.x, at.y);
            }
        }
        onReleased: {
            rest.stop();
            if (carrying)
                gallery.drag.letGo();

        }
        onClicked: {
            if (!carrying)
                add();

        }
        onCanceled: {
            rest.stop();
            if (carrying)
                gallery.drag.reset();

            carrying = false;
        }

        // A finger that moves at once scrolls.
        Timer {
            id: rest

            interval: 260
            onTriggered: entry.pickUp(entry.start)
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.radiusTile
            color: entry.pressed ? Theme.tilePressed : entry.containsMouse ? Theme.tileHover : Theme.tile
            border.color: entry.activeFocus && entry.byKeyboard ? Theme.accent : Theme.raisedHover
            border.width: entry.activeFocus && entry.byKeyboard ? 2 : 1

            Behavior on color {
                ColorAnimation {
                    duration: Theme.quickDuration
                }
            }
        }

        Rectangle {
            id: circle

            x: Theme.px(10)
            anchors.verticalCenter: parent.verticalCenter
            width: Theme.px(34)
            height: width
            radius: width / 2
            color: Theme.raised

            Glyph {
                anchors.centerIn: parent
                name: entry.modelData.glyph
                size: Theme.px(18)
                color: Theme.textSoft
            }
        }

        Column {
            anchors.left: circle.right
            anchors.leftMargin: Theme.px(10)
            anchors.right: parent.right
            anchors.rightMargin: Theme.px(10)
            anchors.verticalCenter: parent.verticalCenter

            Caption {
                id: name

                width: parent.width
                words: gallery.layout.names[entry.moduleId]
                color: Theme.text
                font.pixelSize: Theme.fontBody
                font.weight: Font.DemiBold
            }

            PlasmaLabel {
                id: what

                width: parent.width
                Accessible.ignored: true
                text: gallery.layout.descriptions[entry.moduleId]
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
    }
}
