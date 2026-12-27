import QtQuick
import QtQuick.Layouts
import ".."

Item {
    id: musicCompact

    required property var media

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 1
        spacing: 5

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 2

            PlasmaLabel {
                Layout.fillWidth: true
                text: musicCompact.media.title
                color: "#e9e9ef"
                font.pixelSize: 9
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            ProgressBar {
                Layout.fillWidth: true
                Layout.preferredHeight: 3
                visible: musicCompact.media.length > 0
                from: 0
                to: 1
                value: musicCompact.media.progress
                accent: "#5ac8fa"
            }
        }

        AudioBars {
            Layout.preferredWidth: 27
            Layout.preferredHeight: Math.max(14, musicCompact.height - 6)
            Layout.alignment: Qt.AlignVCenter
            playing: musicCompact.media.playing
        }
    }
}
