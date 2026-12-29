import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

QQC2.CheckBox {
    font.family: Kirigami.Theme.defaultFont.family
    font.styleName: ""
    // "Pictures: Show them"
    Accessible.name: (Kirigami.FormData.label + " " + text).trim()
}
