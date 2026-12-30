import QtQuick
import ".."
import "../theme"

// The open view of a level or an alert: a symbol, a title, and a bar or a second line.
Item {
    id: page

    property string glyph: ""
    property string title: ""
    property string subtitle: ""
    property color accent: Theme.accent
    // The circle has the accent colour, instead of only what is in it.
    property bool filled: false
    // A ring around the symbol, or a bar below the title; -1 for none.
    property real progress: -1
    property real level: -1

    Rectangle {
        id: circle

        anchors.left: parent.left
        anchors.leftMargin: Theme.padding
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.px(44)
        height: width
        radius: width / 2
        color: page.progress >= 0 ? "transparent" : page.filled ? page.accent : Theme.raised

        Ring {
            anchors.fill: parent
            thickness: Theme.px(3)
            value: page.progress
            color: page.accent
        }

        Glyph {
            anchors.centerIn: parent
            name: page.glyph
            size: Theme.px(22)
            color: page.progress >= 0 ? page.accent : page.filled ? Theme.ink : Theme.text
        }
    }

    Column {
        anchors.left: circle.right
        anchors.leftMargin: Theme.px(12)
        anchors.right: parent.right
        anchors.rightMargin: Theme.padding + Theme.px(4)
        anchors.verticalCenter: parent.verticalCenter
        spacing: page.level >= 0 ? Theme.px(8) : Theme.px(1)

        Item {
            width: parent.width
            height: title.height

            PlasmaLabel {
                id: title

                width: parent.width - (value.visible ? value.width + Theme.px(8) : 0)
                text: page.title
                textFormat: Text.PlainText
                color: Theme.text
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            PlasmaLabel {
                id: value

                anchors.right: parent.right
                visible: page.level >= 0
                text: page.subtitle
                color: Theme.textMuted
                font.pixelSize: Theme.fontPill
            }
        }

        ProgressBar {
            width: parent.width
            height: Theme.px(6)
            visible: page.level >= 0
            value: Math.max(0, page.level)
            color: page.accent
        }

        PlasmaLabel {
            width: parent.width
            visible: page.level < 0 && text.length > 0
            text: page.subtitle
            textFormat: Text.PlainText
            color: Theme.textMuted
            font.pixelSize: Theme.fontBody
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }
}
