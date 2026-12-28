import QtQuick
import org.kde.kirigami as Kirigami
import "../theme"

// The text of an open notification.
Text {
    textFormat: Text.PlainText
    color: Theme.textSoft
    font.family: Kirigami.Theme.defaultFont.family
    font.pixelSize: Theme.fontBody
    lineHeightMode: Text.FixedHeight
    lineHeight: Theme.line(16)
    wrapMode: Text.Wrap
    elide: Text.ElideRight
}
