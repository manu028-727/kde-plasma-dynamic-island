import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

Item {
    id: keyboardPage

    required property var layouts

    RowLayout {
        anchors.fill: parent
        spacing: 12

        Rectangle {
            Layout.preferredWidth: 58
            Layout.preferredHeight: 58
            Layout.alignment: Qt.AlignVCenter
            radius: Theme.radiusPicture
            color: Theme.card
            border.color: Theme.edge
            border.width: 1

            Kirigami.Icon {
                anchors.centerIn: parent
                width: 32
                height: 32
                source: "input-keyboard"
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            PlasmaLabel {
                Layout.fillWidth: true
                text: i18n("Keyboard layout")
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
                font.weight: Font.DemiBold
            }

            PlasmaLabel {
                Layout.fillWidth: true
                text: keyboardPage.layouts.longName
                color: Theme.text
                font.pixelSize: Theme.fontLarge
                font.weight: Font.Bold
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            PlasmaLabel {
                Layout.fillWidth: true
                text: keyboardPage.layouts.displayName
                visible: text.length > 0 && text !== keyboardPage.layouts.longName
                color: Theme.textMuted
                font.pixelSize: Theme.fontBody
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }

        Rectangle {
            Layout.preferredWidth: Math.max(40, layoutCode.implicitWidth + 18)
            Layout.preferredHeight: 32
            radius: Theme.radiusRow
            color: Theme.tilePressed
            border.color: Theme.edgeStrong
            border.width: 1

            PlasmaLabel {
                id: layoutCode

                anchors.centerIn: parent
                text: keyboardPage.layouts.shortName.toUpperCase()
                color: Theme.text
                font.pixelSize: Theme.fontLabel
                font.weight: Font.Bold
            }
        }
    }
}
