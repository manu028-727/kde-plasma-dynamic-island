import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// A slider for the settings page, with its value beside it.
RowLayout {
    id: row

    property alias value: slider.value
    property alias from: slider.from
    property alias to: slider.to
    property alias stepSize: slider.stepSize

    QQC2.Slider {
        id: slider

        Accessible.name: row.Kirigami.FormData.label.replace(/\s*:$/, "")
        Layout.preferredWidth: Kirigami.Units.gridUnit * 12
        snapMode: QQC2.Slider.SnapAlways
        wheelEnabled: false
    }

    PlasmaLabel {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 3
        text: i18nc("a percentage", "%1%", Math.round(slider.value))
    }
}
