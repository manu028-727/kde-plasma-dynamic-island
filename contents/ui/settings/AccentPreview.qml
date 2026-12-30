import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../system/AccentColor.js" as AccentColor

// The pill in the chosen colour, before it is applied.
Rectangle {
    id: preview

    required property color wanted
    readonly property var readable: AccentColor.readable(wanted.r, wanted.g, wanted.b)
    readonly property color accent: Qt.rgba(readable.r, readable.g, readable.b, 1)
    readonly property color progress: AccentColor.isSignal(accent.r, accent.g, accent.b) ? "#cbd5e1" : accent

    Accessible.ignored: true
    implicitWidth: row.width + Kirigami.Units.gridUnit * 1.4
    implicitHeight: Kirigami.Units.gridUnit * 2
    radius: height / 2
    color: "#07090b"

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Kirigami.Units.gridUnit * 0.6

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: Kirigami.Units.gridUnit * 1.4
            height: width
            radius: width / 2
            color: preview.accent

            Glyph {
                anchors.centerIn: parent
                name: "bluetooth"
                size: parent.width * 0.6
                color: "#061018"
            }
        }

        PlasmaLabel {
            anchors.verticalCenter: parent.verticalCenter
            text: "14:05"
            color: "#f8fafc"
            font.weight: Font.DemiBold
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: Kirigami.Units.gridUnit * 4
            height: Kirigami.Units.gridUnit * 0.3
            radius: height / 2
            color: "#232a31"

            Rectangle {
                width: parent.width * 0.62
                height: parent.height
                radius: height / 2
                color: preview.progress
            }
        }
    }
}
