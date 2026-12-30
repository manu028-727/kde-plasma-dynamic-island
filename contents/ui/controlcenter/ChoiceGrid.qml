import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

// Buttons that share the room in a tile evenly, in as many rows as they need. Each has a symbol,
// with its text below or beside it if there is room for all of the texts.
Item {
    id: grid

    // Each is { glyph, text, run }. It may have a label, which is shorter than the text, and
    // checked, for the one that is in use.
    property var choices: []

    readonly property int gap: Theme.px(6)
    readonly property int smallest: Theme.px(32)
    readonly property int mostColumns: Math.max(1, Math.floor((width + gap) / (smallest + gap)))
    readonly property int mostRows: Math.max(1, Math.floor((height + gap) / (smallest + gap)))
    readonly property int rows: Math.max(1, Math.min(mostRows, Math.ceil(choices.length / mostColumns)))
    readonly property int columns: Math.max(1, Math.min(mostColumns, Math.ceil(choices.length / rows)))
    readonly property var shown: choices.slice(0, rows * columns)
    readonly property real cellWidth: (width - gap * (columns - 1)) / columns
    readonly property real cellHeight: Math.min(Theme.px(84), (height - gap * (rows - 1)) / rows)
    readonly property int glyphSize: Theme.px(18)
    readonly property real longest: Math.max(0, ...shown.map((choice) => Math.ceil(metrics.advanceWidth(labelOf(choice)))))
    readonly property bool labelBeside: longest + glyphSize + Theme.px(6) + Theme.px(16) <= cellWidth
    readonly property bool labelBelow: !labelBeside && longest + Theme.px(6) <= cellWidth && glyphSize + metrics.height + Theme.px(12) <= cellHeight

    function labelOf(choice) {
        return choice?.label ?? choice?.text ?? "";
    }

    FontMetrics {
        id: metrics

        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontSmall
        font.weight: Font.DemiBold
    }

    Repeater {
        // The buttons stay when something about them changes, and with them the keyboard.
        model: grid.shown.length

        MouseArea {
            id: cell

            required property int index
            readonly property var choice: grid.shown[index] ?? null
            readonly property string glyph: choice?.glyph ?? ""
            readonly property string text: choice?.text ?? ""
            readonly property bool checked: choice?.checked ?? false
            readonly property color ink: checked ? Theme.ink : Theme.text
            property bool byKeyboard: true

            x: Math.round((index % grid.columns) * (grid.cellWidth + grid.gap))
            y: Math.round(Math.floor(index / grid.columns) * (grid.cellHeight + grid.gap))
            width: Math.floor(grid.cellWidth)
            height: Math.floor(grid.cellHeight)
            hoverEnabled: true
            opacity: enabled ? 1 : 0.35
            activeFocusOnTab: enabled
            Accessible.role: Accessible.Button
            Accessible.name: text
            Accessible.checkable: choice?.checked !== undefined
            Accessible.checked: checked
            Accessible.onPressAction: choice.run()
            Keys.onSpacePressed: choice.run()
            Keys.onReturnPressed: choice.run()
            Keys.onEnterPressed: choice.run()
            onPressed: {
                byKeyboard = false;
                forceActiveFocus();
            }
            onClicked: choice.run()
            onFocusChanged: {
                if (!focus)
                    byKeyboard = true;

            }

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.quickDuration
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: Math.min(Theme.radiusRow, height / 2)
                color: cell.checked ? cell.choice.accent ?? Theme.accent : cell.pressed ? Theme.raisedPressed : cell.containsMouse ? Theme.raisedHover : Theme.raised
                border.color: cell.checked ? Theme.text : Theme.accent
                border.width: cell.activeFocus && cell.byKeyboard ? 2 : 0

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.quickDuration
                    }
                }
            }

            Grid {
                anchors.centerIn: parent
                columns: grid.labelBeside ? 2 : 1
                rowSpacing: Theme.px(3)
                columnSpacing: Theme.px(6)
                horizontalItemAlignment: Grid.AlignHCenter
                verticalItemAlignment: Grid.AlignVCenter

                Glyph {
                    visible: cell.glyph.length > 0
                    name: cell.glyph
                    size: grid.glyphSize
                    color: cell.choice?.color ?? cell.ink
                }

                PlasmaLabel {
                    visible: cell.glyph.length === 0 || grid.labelBeside || grid.labelBelow
                    width: Math.min(implicitWidth, cell.width - Theme.px(4))
                    text: grid.labelOf(cell.choice)
                    textFormat: Text.PlainText
                    Accessible.ignored: true
                    color: cell.ink
                    font: metrics.font
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }

            QQC2.ToolTip.visible: (containsMouse || activeFocus && byKeyboard) && text.length > 0 && (!grid.labelBeside && !grid.labelBelow || text !== grid.labelOf(choice))
            QQC2.ToolTip.text: text
            QQC2.ToolTip.delay: 500
        }
    }
}
