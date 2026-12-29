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
    // The number on the symbol, while there is only that.
    property int badge: count
    property var actions: []
    // What to say instead of rows.
    property string emptyText: ""
    property int rowHeight: Theme.px(44)
    readonly property int rowGap: Theme.px(4)
    readonly property int headerHeight: Theme.px(34)
    // How many rows fit, leaving a line for "more" if they don't all.
    readonly property int capacity: Math.max(1, Math.floor((height - headerHeight - 2 * Theme.tilePadding + Theme.px(4) - (count > fitting ? Theme.px(14) : 0)) / (rowHeight + rowGap)))
    readonly property int fitting: Math.max(1, Math.floor((height - headerHeight - 2 * Theme.tilePadding + Theme.px(4)) / (rowHeight + rowGap)))
    readonly property bool symbolOnly: width < Theme.px(140) || height < Theme.px(100)
    default property alias rows: list.data
    // Which of them is the first one shown, when there are more than fit.
    property int first: 0
    readonly property int remaining: count - first - capacity

    // The rows to show out of these.
    function pageOf(all) {
        return all.slice(first, first + capacity);
    }

    onCountChanged: {
        if (first >= count)
            first = 0;

    }
    onCapacityChanged: first = 0

    signal symbolClicked()

    MouseArea {
        anchors.fill: parent
        enabled: tile.symbolOnly
        onClicked: tile.symbolClicked()
    }

    Rectangle {
        id: circle

        x: tile.symbolOnly ? (tile.width - width) / 2 : Theme.tilePadding
        y: tile.symbolOnly ? (tile.height - height) / 2 : Theme.tilePadding
        width: tile.symbolOnly ? Math.max(Theme.px(24), Math.min(Theme.px(40), tile.width - Theme.px(10), tile.height - Theme.px(10))) : tile.headerHeight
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
        visible: tile.symbolOnly && tile.badge > 0
        x: circle.x + circle.width - width * 0.6
        y: circle.y - Theme.px(3)
        width: Math.max(Theme.px(17), number.implicitWidth + Theme.px(9))
        height: Theme.px(17)
        radius: height / 2
        color: Theme.text

        PlasmaLabel {
            id: number

            anchors.centerIn: parent
            text: tile.badge
            color: Theme.ink
            font.pixelSize: Theme.fontSmall
            font.weight: Font.Bold
        }
    }

    Column {
        visible: !tile.symbolOnly
        anchors.left: circle.right
        anchors.leftMargin: Theme.px(10)
        anchors.right: corner.left
        anchors.rightMargin: Theme.px(8)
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
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: circle.verticalCenter
        visible: !tile.symbolOnly
        actions: tile.width >= Theme.px(190) ? tile.actions : tile.actions.slice(0, 1)
    }

    Column {
        id: list

        visible: !tile.symbolOnly && tile.count > 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: circle.bottom
        anchors.leftMargin: Theme.px(6)
        anchors.rightMargin: Theme.px(6)
        anchors.topMargin: Theme.px(8)
        spacing: tile.rowGap
    }

    MouseArea {
        id: more

        visible: !tile.symbolOnly && tile.count > tile.capacity
        anchors.right: parent.right
        anchors.rightMargin: Theme.px(6)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.px(2)
        width: moreLabel.implicitWidth + Theme.px(12)
        height: Theme.px(18)
        hoverEnabled: true
        activeFocusOnTab: visible
        Accessible.role: Accessible.Button
        Accessible.name: moreLabel.text
        Accessible.onPressAction: turn()
        Keys.onSpacePressed: turn()
        Keys.onReturnPressed: turn()
        Keys.onEnterPressed: turn()
        onClicked: turn()

        function turn() {
            tile.first = tile.remaining > 0 ? tile.first + tile.capacity : 0;
        }

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: more.pressed ? Theme.raised : more.containsMouse ? Theme.tilePressed : "transparent"
            border.color: Theme.sea
            border.width: more.activeFocus && !more.containsMouse ? 2 : 0
        }

        PlasmaLabel {
            id: moreLabel

            anchors.centerIn: parent
            text: tile.remaining > 0 ? i18n("+%1 more", tile.remaining) : i18n("Back to the first")
            color: more.containsMouse ? Theme.textSoft : Theme.textMuted
            font.pixelSize: Theme.fontSmall
            Accessible.ignored: true
        }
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
