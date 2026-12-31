import QtQuick
import ".."
import "../theme"

// A row that is chosen, or not, with a click: a sound output, a Bluetooth device.
MouseArea {
    id: row

    property bool chosen: false
    // Only one of them can be.
    property bool exclusive: false
    // Nothing to choose, a click only opens something.
    property bool plain: false
    // What kind of thing it is. Without a symbol, there is only a dot.
    property string glyph: ""
    // The charge of its battery, from 0 to 1, or -1 for none.
    property real level: -1
    // Something is happening with it already.
    property bool waiting: false
    property string title: ""
    property string detail: ""
    // For where there is no room for all of it.
    property string detailShort: ""
    // A small symbol at the end.
    property string mark: ""

    // It is also clicked with the right button.
    property bool hasMenu: false

    acceptedButtons: hasMenu ? Qt.LeftButton | Qt.RightButton : Qt.LeftButton
    hoverEnabled: true
    activeFocusOnTab: enabled
    Accessible.role: plain ? Accessible.Button : exclusive ? Accessible.RadioButton : Accessible.CheckBox
    Accessible.name: title
    Accessible.description: detail
    Accessible.checkable: !plain
    Accessible.checked: chosen && !plain
    Accessible.onPressAction: clicked(null)
    Accessible.onToggleAction: clicked(null)
    Keys.onSpacePressed: clicked(null)
    Keys.onReturnPressed: clicked(null)
    Keys.onEnterPressed: clicked(null)

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusRow
        color: Theme.tileHover
    }

    TileHighlight {
        area: row
        radius: Theme.radiusRow
        color: row.pressed ? Theme.raised : Theme.tilePressed
    }

    Rectangle {
        id: dot

        x: row.glyph === "" ? Theme.px(12) : Theme.px(6)
        anchors.verticalCenter: parent.verticalCenter
        width: row.glyph === "" ? Theme.px(8) : Math.min(Theme.px(26), parent.height - Theme.px(8))
        height: width
        radius: width / 2
        color: row.waiting ? Theme.sand : row.chosen && row.level < 0 ? row.glyph === "" ? Theme.mint : Theme.accent : row.glyph === "" ? Theme.textFaint : row.level >= 0 ? "transparent" : Theme.raised

        Behavior on color {
            ColorAnimation {
                duration: Theme.quickDuration
            }
        }

        Ring {
            anchors.fill: parent
            visible: row.level >= 0 && !row.waiting
            thickness: Theme.px(2.5)
            value: row.level
            color: row.level <= 0.15 ? Theme.coral : Theme.progress
        }

        Glyph {
            anchors.centerIn: parent
            visible: row.glyph !== ""
            name: row.glyph
            size: Math.round(parent.width * 0.56)
            color: row.waiting || row.chosen && row.level < 0 ? Theme.ink : row.chosen ? Theme.text : Theme.textMuted
        }
    }

    Column {
        anchors.left: dot.right
        anchors.leftMargin: Theme.px(10)
        anchors.right: marked.visible ? marked.left : parent.right
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: parent.verticalCenter

        Caption {
            width: parent.width
            words: row.title
            color: row.chosen || row.waiting ? Theme.text : Theme.textSoft
            font.pixelSize: Theme.fontBody
            font.weight: Font.DemiBold
        }

        Caption {
            width: parent.width
            visible: text.length > 0
            words: row.detail
            shortWords: row.detailShort
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
    }

    Glyph {
        id: marked

        visible: row.mark !== ""
        anchors.right: parent.right
        anchors.rightMargin: Theme.px(10)
        anchors.verticalCenter: parent.verticalCenter
        name: row.mark || "lock"
        size: Theme.px(14)
        color: Theme.textFaint
    }
}
