import QtQuick
import ".."
import "../theme"
import "ModuleRegistry.js" as ModuleRegistry

// The ready-made sizes for the tile that has been chosen, each drawn as what it is.
Rectangle {
    id: strip

    required property var app
    readonly property ControlLayout layout: app.layout
    // Kept while it fades out.
    property string moduleId: ""
    readonly property string wanted: layout.chosenId
    readonly property var place: layout.tiles.find((tile) => tile.id === moduleId) ?? null

    onWantedChanged: {
        if (wanted !== "")
            moduleId = wanted;

    }

    width: row.width + Theme.px(12)
    height: Theme.px(44)
    radius: height / 2
    color: Theme.raisedHover
    border.color: Theme.raisedPressed
    border.width: 1

    // What is between the buttons belongs to it as well.
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
    }

    Row {
        id: row

        x: Theme.px(6)
        height: parent.height
        spacing: Theme.px(2)

        Repeater {
            model: ModuleRegistry.sizesOf(strip.moduleId)

            MouseArea {
                id: choice

                required property var modelData
                readonly property bool current: strip.place !== null && strip.place.w === modelData[0] && strip.place.h === modelData[1]

                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(36)
                height: Theme.px(32)
                hoverEnabled: true
                Accessible.role: Accessible.RadioButton
                Accessible.name: i18n("%1 wide, %2 high", modelData[0], modelData[1])
                Accessible.checkable: true
                Accessible.checked: current
                Accessible.onPressAction: clicked(null)
                onClicked: strip.layout.setSize(strip.moduleId, modelData[0], modelData[1])

                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    color: choice.current ? Theme.text : choice.pressed ? Theme.raisedPressed : choice.containsMouse ? Theme.raisedPressed : "transparent"

                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.quickDuration
                        }
                    }
                }

                Rectangle {
                    readonly property real unit: Theme.px(24) / 8

                    anchors.centerIn: parent
                    width: Math.max(Theme.px(5), choice.modelData[0] * unit)
                    height: Math.max(Theme.px(5), choice.modelData[1] * unit)
                    radius: Math.min(Theme.px(3), Math.min(width, height) / 2)
                    color: choice.current ? Theme.ink : Theme.textSoft
                }
            }
        }

        PlasmaLabel {
            width: Theme.px(44)
            height: parent.height
            Accessible.ignored: true
            text: strip.place ? strip.place.w + " × " + strip.place.h : ""
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }
}
