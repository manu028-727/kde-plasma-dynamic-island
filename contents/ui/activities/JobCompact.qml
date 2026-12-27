import QtQuick
import QtQuick.Layouts
import ".."
import "../theme"

Item {
    id: jobCompact

    required property var jobs

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 2
        spacing: 2

        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            PlasmaLabel {
                Layout.fillWidth: true
                text: jobCompact.jobs.title
                color: Theme.text
                font.pixelSize: Theme.fontSmall
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            PlasmaLabel {
                visible: jobCompact.jobs.percentage >= 0
                text: jobCompact.jobs.percentage + "%"
                color: Theme.text
                font.pixelSize: Theme.fontSmall
                font.weight: Font.Bold
            }
        }

        ProgressBar {
            Layout.fillWidth: true
            Layout.preferredHeight: 3
            from: 0
            to: 100
            value: Math.max(0, jobCompact.jobs.percentage)
            accent: Theme.green
        }
    }
}
