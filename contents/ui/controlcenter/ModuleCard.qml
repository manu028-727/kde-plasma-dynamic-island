import QtQuick
import ".."
import "../theme"
import "ModuleRegistry.js" as ModuleRegistry

// The frame around one tile. In edit mode it can be dragged, and resized by its corner.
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

    radius: Theme.radiusCard
    color: Theme.card
    border.color: editing ? Theme.edgeStrong : Theme.cardEdge
    border.width: 1
    clip: true
    opacity: drag.active && drag.source === card ? 0 : 1
    z: 2

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.quickDuration
            easing.type: Easing.OutCubic
        }
    }

    Behavior on x {
        enabled: card.editing

        NumberAnimation {
            duration: Theme.quickDuration
            easing.type: Easing.OutCubic
        }
    }

    Behavior on y {
        enabled: card.editing

        NumberAnimation {
            duration: Theme.quickDuration
            easing.type: Easing.OutCubic
        }
    }

    Behavior on width {
        enabled: card.editing

        NumberAnimation {
            duration: Theme.quickDuration
            easing.type: Easing.OutCubic
        }
    }

    Behavior on height {
        enabled: card.editing

        NumberAnimation {
            duration: Theme.quickDuration
            easing.type: Easing.OutCubic
        }
    }

    ModuleTile {
        anchors.fill: parent
        anchors.margins: card.editing ? Math.min(8, Math.max(4, Math.min(card.width, card.height) * 0.1)) : 0
        app: card.app
        moduleId: card.moduleId
    }

    Loader {
        anchors.fill: parent
        active: card.editing
        sourceComponent: editHandles
    }

    Component {
        id: editHandles

        Item {
            Rectangle {
                anchors.fill: parent
                color: "transparent"
                border.color: Theme.edgeStrong
                border.width: 1
                radius: card.radius
            }

            MouseArea {
                id: dragArea

                anchors.fill: parent
                anchors.margins: 2
                hoverEnabled: true
                preventStealing: true
                onPressed: (mouse) => {
                    const point = dragArea.mapToItem(card, mouse.x, mouse.y);
                    card.drag.begin(card, dragArea, mouse, 54, Math.min(card.moduleWidthUnits - 1, Math.floor(point.x / card.gridPitch)), Math.min(card.moduleHeightUnits - 1, Math.floor(point.y / card.gridPitch)));
                }
                onPositionChanged: (mouse) => card.drag.move(dragArea, mouse)
                onReleased: (mouse) => card.drag.drop(dragArea, mouse)
                onCanceled: card.drag.reset()
            }

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.margins: 7
                radius: Theme.radiusLabel
                color: Theme.tileHover
                border.color: Theme.edge
                border.width: 1
                width: moduleLabel.implicitWidth + 16
                height: 22

                PlasmaLabel {
                    id: moduleLabel

                    anchors.centerIn: parent
                    text: ModuleRegistry.info(card.moduleId).name
                    color: Theme.textSoft
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.Bold
                }
            }

            MouseArea {
                id: resizeHandle

                property point start: Qt.point(0, 0)
                property int startWidth: 1
                property int startHeight: 1

                anchors.right: parent.right
                anchors.bottom: parent.bottom
                width: Math.min(34, Math.max(24, Math.min(card.width, card.height) * 0.55))
                height: width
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

                Canvas {
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    width: 24
                    height: 24
                    opacity: resizeHandle.containsMouse ? 1 : 0.62
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.reset();
                        ctx.strokeStyle = Theme.focus;
                        ctx.lineWidth = 2;
                        for (let i = 0; i < 3; ++i) {
                            ctx.beginPath();
                            ctx.moveTo(width - 5 - i * 6, height - 2);
                            ctx.lineTo(width - 2, height - 5 - i * 6);
                            ctx.stroke();
                        }
                    }
                }
            }
        }
    }
}
