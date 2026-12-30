import QtQuick
import ".."
import "../theme"

// One of several downloads or copies in the open island.
Item {
    id: row

    required property var job
    readonly property string name: job.name

    Accessible.role: Accessible.Grouping
    Accessible.name: name
    Accessible.description: [job.percentage >= 0 ? i18nc("a percentage", "%1%", job.percentage) : "", job.statusText].filter((text) => text.length > 0).join(". ")

    Ring {
        id: ring

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.px(30)
        height: width
        thickness: Theme.px(2.5)
        value: Math.max(0, row.job.percentage) / 100
        color: row.job.suspended ? Theme.sand : Theme.progress

        Glyph {
            anchors.centerIn: parent
            name: row.job.suspended ? "pause" : "download"
            size: Theme.px(14)
            weight: 2.2
            color: parent.color
        }
    }

    Column {
        anchors.left: ring.right
        anchors.leftMargin: Theme.px(10)
        anchors.right: buttons.left
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: parent.verticalCenter

        PlasmaLabel {
            width: parent.width
            text: row.name
            textFormat: Text.PlainText
            color: Theme.text
            font.pixelSize: Theme.fontBody
            font.weight: Font.DemiBold
            elide: Text.ElideMiddle
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            text: [row.job.percentage >= 0 ? i18nc("a percentage", "%1%", row.job.percentage) : "", row.job.statusText].filter((text) => text.length > 0).join(", ")
            textFormat: Text.PlainText
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            font.features: ({
                "tnum": 1
            })
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    Row {
        id: buttons

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.px(4)

        IslandButton {
            visible: row.job.canSuspend
            size: Theme.px(30)
            glyph: row.job.suspended ? "play" : "pause"
            tooltipText: row.job.suspended ? i18n("Resume") : i18n("Pause")
            Accessible.description: row.name
            onClicked: row.job.setSuspended(!row.job.suspended)
        }

        IslandButton {
            visible: row.job.canCancel
            size: Theme.px(30)
            glyph: "close"
            tooltipText: i18n("Cancel")
            Accessible.description: row.name
            onClicked: row.job.cancel()
        }
    }
}
