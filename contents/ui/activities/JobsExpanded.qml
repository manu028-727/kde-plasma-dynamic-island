import QtQuick
import ".."
import "../theme"

// The open downloads and copies: the only one in detail, or a row for each.
Item {
    id: page

    required property var jobs
    // The rows, and the height of each. JobActivity.qml makes room for them.
    required property int shownRows
    required property int rowHeight
    Loader {
        anchors.fill: parent
        active: !page.jobs.several
        sourceComponent: JobExpanded {
            job: page.jobs.latest
        }
    }

    Column {
        visible: page.jobs.several
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Theme.padding
        anchors.rightMargin: Theme.padding
        y: Theme.px(10)

        Repeater {
            model: page.jobs.several ? page.jobs.all.slice(0, page.shownRows) : []

            JobRow {
                required property var modelData

                width: parent.width
                height: page.rowHeight
                job: modelData
            }
        }

        PlasmaLabel {
            visible: page.jobs.count > page.shownRows
            width: parent.width
            height: Theme.px(18)
            text: i18n("+%1 more", page.jobs.count - page.shownRows)
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }
}
