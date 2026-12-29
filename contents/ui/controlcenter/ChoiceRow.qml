import QtQuick
import ".."
import "../theme"

// A row that is chosen, or not, with a click: a sound output, a Bluetooth device.
MouseArea {
    id: row

    property bool chosen: false
    // Only one of them can be.
    property bool exclusive: false
    // Something is happening with it already.
    property bool waiting: false
    property string title: ""
    property string detail: ""

    hoverEnabled: true
    activeFocusOnTab: enabled
    Accessible.role: exclusive ? Accessible.RadioButton : Accessible.CheckBox
    Accessible.name: title
    Accessible.description: detail
    Accessible.checkable: true
    Accessible.checked: chosen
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

        x: Theme.px(12)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.px(8)
        height: width
        radius: width / 2
        color: row.waiting ? Theme.sand : row.chosen ? Theme.mint : Theme.textFaint
    }

    Column {
        anchors.left: dot.right
        anchors.leftMargin: Theme.px(10)
        anchors.right: parent.right
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: parent.verticalCenter

        PlasmaLabel {
            width: parent.width
            text: row.title
            textFormat: Text.PlainText
            Accessible.ignored: true
            color: Theme.text
            font.pixelSize: Theme.fontBody
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: text.length > 0
            text: row.detail
            textFormat: Text.PlainText
            Accessible.ignored: true
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }
}
