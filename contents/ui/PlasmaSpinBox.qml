import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

QQC2.SpinBox {
    font.family: Kirigami.Theme.defaultFont.family
    font.styleName: ""
    // Scrolling the page must not change what is under the pointer.
    wheelEnabled: false
}
