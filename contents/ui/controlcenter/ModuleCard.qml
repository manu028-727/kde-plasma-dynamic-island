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

    radius: Math.min(Theme.radiusTile, width / 2, height / 2)
    color: Theme.tile
    opacity: drag.active && drag.source === card ? 0 : 1

    component Glide: NumberAnimation {
        duration: Theme.quickDuration
        easing.type: Easing.OutCubic
    }

    Behavior on opacity {
        Glide {
        }
    }

    Behavior on x {
        enabled: card.editing

        Glide {
        }
    }

    Behavior on y {
        enabled: card.editing

        Glide {
        }
    }

    Behavior on width {
        enabled: card.editing

        Glide {
        }
    }

    Behavior on height {
        enabled: card.editing

        Glide {
        }
    }

    // A click beside a button, or on one that is switched off, must not close the island.
    MouseArea {
        anchors.fill: parent
    }

    ModuleTile {
        anchors.fill: parent
        app: card.app
        moduleId: card.moduleId
        opacity: card.editing ? 0 : 1
        visible: opacity > 0

        Behavior on opacity {
            Glide {
            }
        }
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
                radius: card.radius
                color: dragArea.containsMouse || resizeHandle.containsMouse ? Qt.alpha(Theme.text, 0.05) : "transparent"
                border.color: dragArea.containsMouse || resizeHandle.containsMouse ? Theme.sea : Theme.raisedHover
                border.width: 1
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
                    text: ModuleRegistry.info(card.moduleId).name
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
                    color: parent.containsMouse || parent.pressed ? Theme.sea : Theme.textMuted
                }
            }
        }
    }
}
