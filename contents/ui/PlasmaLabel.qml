import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Never markup: names of songs, messages and devices come from elsewhere. One that looks like
// HTML would be drawn like that, and could even load a picture from the Internet.
QQC2.Label {
    textFormat: Text.PlainText
    font.family: Kirigami.Theme.defaultFont.family
    font.styleName: ""
}
