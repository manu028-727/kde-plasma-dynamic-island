import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

QQC2.SpinBox {
    font.family: Kirigami.Theme.defaultFont.family
    // What a screen reader calls it.
    property string spokenName: Kirigami.FormData.label

    font.styleName: ""
    Accessible.name: spokenName.replace(/\s*:$/, "")
    // Scrolling the page must not change what is under the pointer.
    wheelEnabled: false
}
