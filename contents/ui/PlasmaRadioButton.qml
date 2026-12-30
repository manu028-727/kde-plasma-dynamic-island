import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

QQC2.RadioButton {
    font.family: Kirigami.Theme.defaultFont.family
    font.styleName: ""
    Accessible.name: text
}
