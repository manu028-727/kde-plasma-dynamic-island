import QtQuick
import ".."
import "../theme"

// A tile with a heading and rows below it. Small, it is only the symbol, with a number if
// there is something to count.
Item {
    id: tile

    property string glyph: ""
    property string title: ""
    property string status: ""
    property bool active: false
    property color accent: Theme.sea
    property int count: 0
    property var actions: []
    // What to say instead of rows.
    property string emptyText: ""
    property int rowHeight: 44
    readonly property int rowGap: 4
    readonly property int headerHeight: 34
    // How many rows fit, leaving a line for "more" if they don't all.
    readonly property int capacity: Math.max(1, Math.floor((height - headerHeight - 2 * Theme.tilePadding + 4 - (count > fitting ? 14 : 0)) / (rowHeight + rowGap)))
    readonly property int fitting: Math.max(1, Math.floor((height - headerHeight - 2 * Theme.tilePadding + 4) / (rowHeight + rowGap)))
    readonly property bool symbolOnly: width < 140 || height < 100
    default property alias rows: list.data

    Rectangle {
        id: circle

        x: tile.symbolOnly ? (tile.width - width) / 2 : Theme.tilePadding
        y: tile.symbolOnly ? (tile.height - height) / 2 : Theme.tilePadding
        width: tile.symbolOnly ? Math.max(24, Math.min(40, tile.width - 10, tile.height - 10)) : tile.headerHeight
        height: width
        radius: width / 2
        color: tile.active ? tile.accent : Theme.raised

        Glyph {
            anchors.centerIn: parent
            name: tile.glyph
            size: Math.round(parent.width * 0.54)
            color: tile.active ? Theme.ink : Theme.textSoft
        }
    }

    Rectangle {
        visible: tile.symbolOnly && tile.count > 0
        x: circle.x + circle.width - width * 0.6
        y: circle.y - 3
        width: Math.max(17, number.implicitWidth + 9)
        height: 17
        radius: 8.5
        color: Theme.text

        PlasmaLabel {
            id: number

            anchors.centerIn: parent
            text: tile.count
            color: Theme.ink
            font.pixelSize: Theme.fontSmall
            font.weight: Font.Bold
        }
    }

    Column {
        visible: !tile.symbolOnly
        anchors.left: circle.right
        anchors.leftMargin: 10
        anchors.right: corner.left
        anchors.rightMargin: 8
        anchors.verticalCenter: circle.verticalCenter

        PlasmaLabel {
            width: parent.width
            text: tile.title
            color: Theme.text
            font.pixelSize: Theme.fontPill
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: text.length > 0
            text: tile.status
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    TileActions {
        id: corner

        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: circle.verticalCenter
        visible: !tile.symbolOnly
        actions: tile.width >= 190 ? tile.actions : tile.actions.slice(0, 1)
    }

    Column {
        id: list

        visible: !tile.symbolOnly && tile.count > 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: circle.bottom
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        anchors.topMargin: 8
        spacing: tile.rowGap
    }

    PlasmaLabel {
        visible: !tile.symbolOnly && tile.count > tile.capacity
        anchors.right: parent.right
        anchors.rightMargin: Theme.tilePadding
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 6
        text: i18n("+%1 more", tile.count - tile.capacity)
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }

    PlasmaLabel {
        visible: !tile.symbolOnly && tile.count === 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: circle.bottom
        anchors.bottom: parent.bottom
        anchors.margins: Theme.tilePadding
        text: tile.emptyText
        color: Theme.textFaint
        font.pixelSize: Theme.fontBody
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
    }
}
