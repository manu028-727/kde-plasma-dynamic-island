import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

Item {
    id: jobPage

    required property var jobs

    RowLayout {
        anchors.fill: parent
        spacing: 10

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
                width: 34
                height: 34
                source: jobPage.jobs.icon
                fallback: "folder-download"
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            PlasmaLabel {
                Layout.fillWidth: true
                text: jobPage.jobs.title
                color: Theme.text
                font.pixelSize: Theme.fontTitle
                font.weight: Font.Bold
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            PlasmaLabel {
                Layout.fillWidth: true
                text: jobPage.jobs.subtitle
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 5

                ProgressBar {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 5
                    from: 0
                    to: 100
                    value: Math.max(0, jobPage.jobs.percentage)
                    accent: jobPage.jobs.suspended ? Theme.orange : Theme.green
                }

                PlasmaLabel {
                    visible: jobPage.jobs.percentage >= 0
                    text: jobPage.jobs.percentage + "%"
                    color: jobPage.jobs.suspended ? Theme.orange : Theme.text
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.Bold
                }
            }

            PlasmaLabel {
                Layout.fillWidth: true
                text: jobPage.jobs.statusText
                color: Theme.textFaint
                font.pixelSize: Theme.fontTiny
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }

        RowLayout {
            spacing: 5

            IslandButton {
                visible: jobPage.jobs.canSuspend
                iconName: jobPage.jobs.suspended ? "media-playback-start" : "media-playback-pause"
                tooltipText: jobPage.jobs.suspended ? i18n("Resume") : i18n("Pause")
                compact: true
                emphasized: jobPage.jobs.suspended
                onClicked: jobPage.jobs.toggleSuspended()
            }

            IslandButton {
                visible: jobPage.jobs.canCancel
                iconName: "process-stop"
                tooltipText: i18n("Cancel")
                compact: true
                onClicked: jobPage.jobs.cancel()
            }
        }
    }
}
