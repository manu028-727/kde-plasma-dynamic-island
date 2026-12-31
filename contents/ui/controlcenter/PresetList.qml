import QtQuick
import ".."
import "../theme"

// The presets in the tray of the edit mode, and a button that adds the tiles as they are now.
Item {
    id: list

    required property var app
    readonly property var layout: app.layout

    // To be shown in the grid.
    signal wanted(int index)

    function takeFocus() {
        places.itemAt(0)?.forceActiveFocus();
    }

    Flickable {
        id: view

        anchors.left: parent.left
        anchors.right: add.left
        anchors.rightMargin: Theme.px(6)
        height: parent.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentWidth: cards.width
        contentHeight: height

        function show(card) {
            contentX = Math.max(0, Math.min(Math.max(0, contentWidth - width), Math.max(card.x + card.width - width, Math.min(contentX, card.x))));
        }

        Row {
            id: cards

            height: parent.height
            spacing: Theme.px(6)

            Repeater {
                id: places

                // The cards stay when one of them changes, and with them the keyboard.
                model: list.layout.presets.length

                PresetCard {
                    required property int index

                    app: list.app
                    preset: list.layout.presets[index] ?? null
                    chosen: list.layout.chosenPreset === index
                    width: Theme.px(90)
                    height: cards.height
                    onWanted: list.wanted(index)
                    onActiveFocusChanged: {
                        if (activeFocus)
                            view.show(this);

                    }
                    onNamingChanged: {
                        if (naming)
                            Qt.callLater(view.show, this);

                    }
                }
            }
        }

        // There is only one direction.
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: (event) => {
                const way = Math.abs(event.angleDelta.x) > Math.abs(event.angleDelta.y) ? event.angleDelta.x : event.angleDelta.y;
                view.contentX = Math.max(0, Math.min(Math.max(0, view.contentWidth - view.width), view.contentX - way * 0.6));
            }
        }
    }

    // Always in sight, however many there are.
    MouseArea {
        id: add

        property bool byKeyboard: true

        function run() {
            if (list.layout.isPreset)
                return ;

            list.layout.addPreset();
        }

        anchors.right: parent.right
        width: Theme.px(82)
        height: parent.height
        hoverEnabled: true
        activeFocusOnTab: true
        opacity: list.layout.isPreset ? 0.4 : 1
        Accessible.role: Accessible.Button
        Accessible.name: i18n("Save as a preset")
        Accessible.description: list.layout.isPreset ? i18n("These tiles are a preset already.") : ""
        Accessible.onPressAction: run()
        Keys.onSpacePressed: run()
        Keys.onReturnPressed: run()
        Keys.onEnterPressed: run()
        onPressed: {
            byKeyboard = false;
            forceActiveFocus();
        }
        onClicked: run()
        onFocusChanged: {
            if (!focus)
                byKeyboard = true;

        }

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.quickDuration
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.radiusRow
            color: add.containsMouse && !list.layout.isPreset ? Theme.raised : "transparent"
            border.color: add.activeFocus && add.byKeyboard ? Theme.accent : Theme.raisedPressed
            border.width: add.activeFocus && add.byKeyboard ? 2 : 1
        }

        Column {
            anchors.centerIn: parent
            width: parent.width - Theme.px(8)
            spacing: Theme.px(4)

            Glyph {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "plus"
                size: Theme.px(18)
                color: Theme.text
            }

            PlasmaLabel {
                width: parent.width
                Accessible.ignored: true
                text: i18n("Save as a preset")
                color: Theme.textSoft
                font.pixelSize: Theme.fontSmall
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
    }
}
