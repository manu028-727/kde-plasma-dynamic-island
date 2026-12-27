import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."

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
            radius: 16
            color: "#101714"
            border.color: "#243a2b"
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
                color: "#ffffff"
                font.pixelSize: 12
                font.weight: Font.Bold
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            PlasmaLabel {
                Layout.fillWidth: true
                text: jobPage.jobs.subtitle
                color: "#a7aaa9"
                font.pixelSize: 9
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
                    accent: jobPage.jobs.suspended ? "#ff9f0a" : "#42d77d"
                }

                PlasmaLabel {
                    visible: jobPage.jobs.percentage >= 0
                    text: jobPage.jobs.percentage + "%"
                    color: jobPage.jobs.suspended ? "#ffd7a1" : "#c7f9d4"
                    font.pixelSize: 9
                    font.weight: Font.Bold
                }
            }

            PlasmaLabel {
                Layout.fillWidth: true
                text: jobPage.jobs.statusText
                color: "#777f7a"
                font.pixelSize: 8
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
