import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

// The only download or copy, in detail.
Item {
    id: page

    required property var job
    // They stay as they were when it is cancelled, so that they can fade out.
    property string title: ""
    property string name: ""
    property string status: ""

    component Kept: Binding {
        when: page.job.row >= 0
        restoreMode: Binding.RestoreNone
    }

    Kept on title {
        value: page.job.title + (page.job.percentage >= 0 ? " " + i18nc("a percentage", "%1%", page.job.percentage) : "")
    }

    Kept on name {
        value: page.job.fileName || (page.job.subtitle !== page.job.title ? page.job.subtitle : "")
    }

    Kept on status {
        value: page.job.statusText
    }

    Ring {
        id: ring

        anchors.left: parent.left
        anchors.leftMargin: Theme.padding
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.px(52)
        height: Theme.px(52)
        thickness: Theme.px(3)
        value: Math.max(0, page.job.percentage) / 100
        color: page.job.suspended ? Theme.sand : Theme.progress

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Theme.px(28)
            height: Theme.px(28)
            source: page.job.icon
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
            text: page.title
            color: Theme.text
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: text.length > 0
            text: page.name
            color: Theme.textSoft
            font.pixelSize: Theme.fontBody
            elide: Text.ElideMiddle
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: text.length > 0
            text: page.status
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
            visible: page.job.canSuspend
            glyph: page.job.suspended ? "play" : "pause"
            tooltipText: page.job.suspended ? i18n("Resume") : i18n("Pause")
            onClicked: page.job.setSuspended(!page.job.suspended)
        }

        IslandButton {
            visible: page.job.canCancel
            glyph: "close"
            tooltipText: i18n("Cancel")
            onClicked: page.job.cancel()
        }
    }
}
