import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

Item {
    id: page

    required property var jobs

    Ring {
        id: ring

        anchors.left: parent.left
        anchors.leftMargin: Theme.padding
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.px(52)
        height: Theme.px(52)
        thickness: Theme.px(3)
        value: Math.max(0, page.jobs.percentage) / 100
        color: page.jobs.suspended ? Theme.sand : Theme.sea

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Theme.px(28)
            height: Theme.px(28)
            source: page.jobs.icon
            fallback: "folder-download"
            // See NotificationVisual.qml.
            color: Theme.text
        }
    }

    Column {
        anchors.left: ring.right
        anchors.leftMargin: Theme.px(12)
        anchors.right: buttons.left
        anchors.rightMargin: Theme.px(10)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.px(2)

        PlasmaLabel {
            width: parent.width
            text: page.jobs.title + (page.jobs.percentage >= 0 ? " " + page.jobs.percentage + "%" : "")
            color: Theme.text
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: text.length > 0
            text: page.jobs.fileName || (page.jobs.subtitle !== page.jobs.title ? page.jobs.subtitle : "")
            color: Theme.textSoft
            font.pixelSize: Theme.fontBody
            elide: Text.ElideMiddle
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: text.length > 0
            text: page.jobs.statusText
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    Row {
        id: buttons

        anchors.right: parent.right
        anchors.rightMargin: Theme.padding
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.px(6)

        IslandButton {
            visible: page.jobs.canSuspend
            glyph: page.jobs.suspended ? "play" : "pause"
            tooltipText: page.jobs.suspended ? i18n("Resume") : i18n("Pause")
            onClicked: page.jobs.toggleSuspended()
        }

        IslandButton {
            visible: page.jobs.canCancel
            glyph: "close"
            tooltipText: i18n("Cancel")
            onClicked: page.jobs.cancel()
        }
    }
}
