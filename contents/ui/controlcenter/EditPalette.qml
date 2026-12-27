import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."

// The list of all tiles next to the grid in edit mode. Tiles are dragged from here into the
// grid, and dropped here to hide them.
Rectangle {
    id: editPalette

    required property var app
    readonly property TileDrag drag: app.tileDrag

    radius: 20
    color: drag.overPalette ? "#171824" : "#0d0e14"
    border.color: drag.overPalette ? "#8e8eff" : "#282933"
    border.width: drag.overPalette ? 2 : 1
    clip: true

    Behavior on color {
        ColorAnimation {
            duration: 120
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        PlasmaLabel {
            Layout.fillWidth: true
            text: i18n("Modules")
            color: "#f8f8fb"
            font.pixelSize: 12
            font.weight: Font.Bold
        }

        PlasmaLabel {
            Layout.fillWidth: true
            text: editPalette.drag.overPalette ? i18n("Release to hide this tile.") : i18n("Drag into the grid. Drop here to hide.")
            color: editPalette.drag.overPalette ? "#d8d8ff" : "#8f9099"
            font.pixelSize: 9
            wrapMode: Text.WordWrap
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            interactive: !editPalette.drag.busy
            contentWidth: width
            contentHeight: entries.implicitHeight

            ColumnLayout {
                id: entries

                width: parent.width
                spacing: 6

                Repeater {
                    model: editPalette.app.layout.modules

                    delegate: PaletteEntry {
                    }
                }
            }
        }
    }

    component PaletteEntry: Rectangle {
        id: entry

        required property var modelData
        readonly property string moduleId: modelData.id
        readonly property bool fromPalette: true

        function add() {
            editPalette.app.layout.add(moduleId);
        }

        Layout.fillWidth: true
        implicitHeight: 42
        radius: 13
        color: dragArea.pressed ? "#2b2c35" : editPalette.drag.overPalette ? "#25263a" : "#171820"
        border.color: dragArea.activeFocus || editPalette.drag.overPalette ? "#8e8eff" : "#2a2b35"
        border.width: 1
        opacity: editPalette.drag.active && editPalette.drag.source === entry ? 0.48 : 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 9
            anchors.rightMargin: 9
            spacing: 7

            Kirigami.Icon {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                source: editPalette.app.moduleIcon(entry.moduleId)
                color: "#f1f1f6"
            }

            PlasmaLabel {
                Layout.fillWidth: true
                text: entry.modelData.name
                color: "#f1f1f6"
                font.pixelSize: 10
                font.weight: Font.Bold
                elide: Text.ElideRight
            }
        }

        MouseArea {
            id: dragArea

            property point start: Qt.point(0, 0)
            property bool moved: false

            anchors.fill: parent
            hoverEnabled: true
            activeFocusOnTab: true
            preventStealing: true
            Accessible.role: Accessible.Button
            Accessible.name: entry.modelData.name
            Accessible.onPressAction: entry.add()
            Keys.onSpacePressed: entry.add()
            Keys.onReturnPressed: entry.add()
            Keys.onEnterPressed: entry.add()
            onPressed: (mouse) => {
                start = Qt.point(mouse.x, mouse.y);
                moved = false;
                editPalette.drag.begin(entry, dragArea, mouse, 48, 0, 0);
            }
            onPositionChanged: (mouse) => {
                if (Math.abs(mouse.x - start.x) > 8 || Math.abs(mouse.y - start.y) > 8)
                    moved = true;

                editPalette.drag.move(dragArea, mouse);
            }
            onReleased: (mouse) => {
                if (moved)
                    editPalette.drag.drop(dragArea, mouse);
                else
                    editPalette.drag.reset();
            }
            onClicked: {
                if (!moved)
                    entry.add();

            }
            onCanceled: editPalette.drag.reset()
        }
    }
}
