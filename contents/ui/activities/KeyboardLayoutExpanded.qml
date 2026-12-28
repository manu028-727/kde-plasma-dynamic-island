import QtQuick
import ".."
import "../theme"

Item {
    id: page

    required property var layouts

    Rectangle {
        id: code

        anchors.left: parent.left
        anchors.leftMargin: Theme.padding
        anchors.verticalCenter: parent.verticalCenter
        width: 44
        height: 44
        radius: 22
        color: Theme.sea

        PlasmaLabel {
            anchors.centerIn: parent
            text: page.layouts.shortName.toUpperCase()
            color: Theme.ink
            font.pixelSize: Theme.fontLarge
            font.weight: Font.Bold
        }
    }

    Column {
        anchors.left: code.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: Theme.padding
        anchors.verticalCenter: parent.verticalCenter

        PlasmaLabel {
            width: parent.width
            text: i18n("Keyboard layout")
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            elide: Text.ElideRight
        }

        PlasmaLabel {
            width: parent.width
            text: page.layouts.longName
            color: Theme.text
            font.pixelSize: Theme.fontLarge
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }
}
