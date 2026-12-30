import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."

// A few words below a setting.
PlasmaLabel {
    Layout.fillWidth: true
    Layout.maximumWidth: Kirigami.Units.gridUnit * 22
    wrapMode: Text.Wrap
    font.pointSize: Kirigami.Theme.smallFont.pointSize
    opacity: 0.75
}
