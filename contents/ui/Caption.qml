import QtQuick

// A line of text that has to fit, in any language: without room for all of it, it uses the
// shorter words, if there are any. Then it gets a little smaller, and only then it is cut off.
PlasmaLabel {
    id: caption

    property string words: ""
    property string shortWords: ""
    // Of all the words, in their full size.
    readonly property real naturalWidth: Math.ceil(full.advanceWidth)

    text: shortWords.length > 0 && full.advanceWidth > width ? shortWords : words
    textFormat: Text.PlainText
    Accessible.ignored: true
    fontSizeMode: Text.HorizontalFit
    minimumPixelSize: Math.floor(font.pixelSize * 0.91)
    elide: Text.ElideRight
    maximumLineCount: 1

    TextMetrics {
        id: full

        font: caption.font
        text: caption.words
    }
}
