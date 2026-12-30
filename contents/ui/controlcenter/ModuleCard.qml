import QtQuick
import ".."
import "../theme"
import "ModuleRegistry.js" as ModuleRegistry

// The background of one tile. In edit mode it can be dragged, and resized by its corner.
Rectangle {
    id: card

    required property var app
    required property string moduleId
    required property int moduleIndex
    // The size as saved, in cells. Its size on screen follows the preview while editing.
    required property int moduleWidthUnits
    required property int moduleHeightUnits
    // From one cell to the next.
    required property real gridPitch
    readonly property bool fromPalette: false
    readonly property TileDrag drag: app.tileDrag
    readonly property bool editing: app.layout.editing
    // Off while it has no place in the preview. It is there at once then, instead of coming from
    // the corner of the grid.
    property bool placed: true
    property bool settled: false

    onPlacedChanged: settle()

    function settle() {
        if (placed)
            Qt.callLater(() => settled = card.placed);
        else
            settled = false;
    }

    // What is in it. The tiles are often made anew when the edit mode ends.
    property bool waking: !editing && Date.now() - app.layout.editedUntil < 200
    property real contentPresence: editing || waking ? 0 : 1

    Behavior on contentPresence {
        Glide {
        }
    }

    readonly property alias tile: tile

    // A right click, or the menu key while something in the tile has the focus.
    signal menuWanted()

    // Already heard, when it gets the focus back after a step.
    property bool explained: false

    // Arrow keys move it, with Shift they resize it.
    function press(event) {
        const cols = event.key === Qt.Key_Left ? -1 : event.key === Qt.Key_Right ? 1 : 0;
        const rows = event.key === Qt.Key_Up ? -1 : event.key === Qt.Key_Down ? 1 : 0;
        if (cols || rows) {
            if (event.modifiers & Qt.ShiftModifier)
                app.layout.growBy(moduleIndex, cols, rows);
            else
                app.layout.moveBy(moduleIndex, cols, rows);
        } else if (event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace) {
            app.layout.hide(moduleIndex);
        } else {
            return ;
        }
        event.accepted = true;
    }

    activeFocusOnTab: editing
    Accessible.role: editing ? Accessible.Button : Accessible.NoRole
    Accessible.ignored: !editing
    Accessible.name: app.layout.names[moduleId]
    Accessible.description: explained ? "" : i18n("Arrow keys move it, Shift and arrow keys resize it, Delete hides it.")
    Keys.onPressed: (event) => {
        if (editing) {
            press(event);
        } else if (event.key === Qt.Key_Menu) {
            menuWanted();
            event.accepted = true;
        }
    }
    Component.onCompleted: {
        waking = false;
        settle();
        if (editing && app.layout.focusedId === moduleId) {
            app.layout.focusedId = "";
            explained = true;
            forceActiveFocus();
        }
    }

    radius: Math.min(Theme.radiusTile, width / 2, height / 2)
    color: Theme.tile
    opacity: drag.active && drag.source === card ? 0 : 1

    component Glide: NumberAnimation {
        duration: Theme.fadeInDuration
        easing.type: Easing.OutCubic
    }

    Behavior on opacity {
        Glide {
        }
    }

    Behavior on x {
        enabled: card.editing && card.settled

        Glide {
        }
    }

    Behavior on y {
        enabled: card.editing && card.settled

        Glide {
        }
    }

    Behavior on width {
        enabled: card.editing && card.settled

        Glide {
        }
    }

    Behavior on height {
        enabled: card.editing && card.settled

        Glide {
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

    ModuleTile {
        id: tile

        anchors.fill: parent
        app: card.app
        moduleId: card.moduleId
        opacity: card.contentPresence
        visible: opacity > 0
    }

    Loader {
        anchors.fill: parent
        // They fade out when what is in the tile comes back.
        active: card.editing || card.contentPresence < 0.5
        enabled: card.editing
        sourceComponent: editHandles
    }

    Component {
        id: editHandles

        Item {
            id: handles

            // Once what was in the tile has mostly gone. Later on, the tiles are often made anew,
            // and then nothing has to fade.
            readonly property bool arriving: Date.now() - card.app.layout.editingSince < 200

            property real arrived: arriving ? 0 : 1

            opacity: card.editing ? arrived : Math.max(0, 1 - 2 * card.contentPresence)

            SequentialAnimation {
                running: handles.arriving

                PauseAnimation {
                    duration: Theme.fadeOutDuration
                }

                NumberAnimation {
                    target: handles
                    property: "arrived"
                    to: 1
                    duration: Theme.fadeInDuration
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: card.radius
                color: dragArea.containsMouse || resizeHandle.containsMouse ? Qt.alpha(Theme.text, 0.05) : "transparent"
                border.color: card.activeFocus || dragArea.containsMouse || resizeHandle.containsMouse ? Theme.accent : Theme.raisedHover
                border.width: card.activeFocus ? 2 : 1
            }

            // What it is, instead of what it shows.
            Column {
                anchors.centerIn: parent
                width: parent.width - Theme.px(12)
                spacing: Theme.px(5)

                Glyph {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: !label.visible || card.height >= Theme.px(70)
                    name: ModuleRegistry.info(card.moduleId).glyph
                    size: Theme.px(20)
                    color: Theme.textSoft
                }

                PlasmaLabel {
                    id: label

                    width: parent.width
                    visible: card.width >= Theme.px(80)
                    Accessible.ignored: true
                    text: card.app.layout.names[card.moduleId]
                    color: Theme.text
                    font.pixelSize: Theme.fontBody
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
            }

            MouseArea {
                id: dragArea

                anchors.fill: parent
                hoverEnabled: true
                preventStealing: true
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                onPressed: (mouse) => card.drag.begin(card, dragArea, mouse, Theme.px(56), Math.min(card.moduleWidthUnits - 1, Math.floor(mouse.x / card.gridPitch)), Math.min(card.moduleHeightUnits - 1, Math.floor(mouse.y / card.gridPitch)))
                onPositionChanged: (mouse) => card.drag.move(dragArea, mouse)
                onReleased: (mouse) => card.drag.drop(dragArea, mouse)
                onCanceled: card.drag.reset()
            }

            MouseArea {
                id: resizeHandle

                property point start: Qt.point(0, 0)
                property int startWidth: 1
                property int startHeight: 1

                anchors.right: parent.right
                anchors.bottom: parent.bottom
                width: Theme.px(26)
                height: Theme.px(26)
                hoverEnabled: true
                cursorShape: Qt.SizeFDiagCursor
                preventStealing: true
                onPressed: (mouse) => {
                    start = resizeHandle.mapToItem(card.drag.host, mouse.x, mouse.y);
                    startWidth = card.moduleWidthUnits;
                    startHeight = card.moduleHeightUnits;
                    card.drag.beginResize(card);
                }
                onPositionChanged: (mouse) => {
                    if (!pressed)
                        return ;

                    const point = resizeHandle.mapToItem(card.drag.host, mouse.x, mouse.y);
                    card.drag.resize(startWidth + Math.round((point.x - start.x) / card.gridPitch), startHeight + Math.round((point.y - start.y) / card.gridPitch));
                }
                onReleased: card.drag.endResize()
                onCanceled: card.drag.reset()

                // The corner itself, drawn a little stronger.
                Glyph {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: Theme.px(2)
                    anchors.verticalCenterOffset: Theme.px(2)
                    name: "corner"
                    size: Theme.px(18)
                    color: parent.containsMouse || parent.pressed ? Theme.accent : Theme.textMuted
                }
            }
        }
    }
}
