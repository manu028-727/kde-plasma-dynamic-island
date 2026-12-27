import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

MouseArea {
    id: simpleTile

    required property var app
    property string iconName: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false
    property color accent: Theme.blue
    property real progress: -1
    property string detailText: ""
    property string footerText: ""
    property string actionIconName: ""
    property bool available: true
    readonly property bool iconOnly: width < 92 || height < 54
    readonly property bool detailed: !iconOnly && width >= 142 && height >= 88
    readonly property bool tiny: width < 72 || height < 72
    readonly property bool hasAction: actionIconName.length > 0
    readonly property bool showProgressFill: progress >= 0 && !iconOnly && detailed
    readonly property real contentMargin: iconOnly ? 6 : 8
    readonly property real safeProgress: Math.max(0, Math.min(100, progress))

    signal triggered()
    signal actionTriggered()

    hoverEnabled: true
    enabled: !app.layout.editing
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: simpleTile.title.length > 0 ? simpleTile.title : simpleTile.iconName
    Accessible.description: simpleTile.subtitle + (simpleTile.detailText.length > 0 ? ". " + simpleTile.detailText : "")
    Accessible.onPressAction: simpleTile.triggered()
    Keys.onSpacePressed: simpleTile.triggered()
    Keys.onReturnPressed: simpleTile.triggered()
    Keys.onEnterPressed: simpleTile.triggered()
    onPressed: simpleTile.forceActiveFocus()
    onClicked: simpleTile.triggered()

    Rectangle {
        anchors.fill: parent
        radius: Math.min(Theme.radiusCard, Math.min(width, height) / 2)
        color: !simpleTile.available ? Theme.card : simpleTile.pressed ? Theme.tilePressed : simpleTile.containsMouse ? Theme.tileHover : simpleTile.active ? Theme.tileActive : Theme.tile
        border.color: simpleTile.activeFocus ? Theme.focus : simpleTile.active && !simpleTile.iconOnly ? Qt.alpha(simpleTile.accent, 0.42) : Theme.edge
        border.width: 1
    }

    Rectangle {
        visible: simpleTile.showProgressFill
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        width: parent.width
        height: parent.height * simpleTile.safeProgress / 100
        radius: Math.min(Theme.radiusCard, Math.min(parent.width, parent.height) / 2)
        color: simpleTile.accent
        opacity: 0.18
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: simpleTile.contentMargin
        anchors.rightMargin: simpleTile.detailed && simpleTile.hasAction ? 40 : simpleTile.contentMargin
        spacing: simpleTile.iconOnly ? 0 : 8

        Kirigami.Icon {
            Layout.alignment: Qt.AlignCenter
            Layout.preferredWidth: Math.max(18, Math.min(simpleTile.detailed ? 30 : 34, simpleTile.width - simpleTile.contentMargin * 2, simpleTile.height - simpleTile.contentMargin * 2))
            Layout.preferredHeight: Layout.preferredWidth
            source: simpleTile.iconName
            color: simpleTile.active ? simpleTile.accent : Theme.textMuted
            opacity: simpleTile.available ? 1 : 0.45
        }

        ColumnLayout {
            visible: !simpleTile.iconOnly
            Layout.fillWidth: true
            spacing: simpleTile.detailed ? 4 : 1

            PlasmaLabel {
                Layout.fillWidth: true
                text: simpleTile.title
                color: Theme.text
                font.pixelSize: simpleTile.tiny ? Theme.fontBody : Theme.fontLabel
                font.weight: Font.Bold
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            PlasmaLabel {
                Layout.fillWidth: true
                text: simpleTile.subtitle
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            PlasmaLabel {
                visible: simpleTile.detailed && simpleTile.detailText.length > 0
                Layout.fillWidth: true
                text: simpleTile.detailText
                color: Theme.textSoft
                font.pixelSize: Theme.fontBody
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            Rectangle {
                visible: simpleTile.showProgressFill
                Layout.fillWidth: true
                Layout.preferredHeight: 4
                radius: 2
                color: Theme.edge

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: parent.width * simpleTile.safeProgress / 100
                    radius: parent.radius
                    color: simpleTile.accent

                    Behavior on width { NumberAnimation { duration: Theme.quickDuration; easing.type: Easing.OutCubic } }
                }
            }

            PlasmaLabel {
                visible: simpleTile.detailed && simpleTile.footerText.length > 0
                Layout.fillWidth: true
                text: simpleTile.footerText
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }
    }

    IslandButton {
        visible: simpleTile.detailed && simpleTile.hasAction
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 8
        width: 26
        height: 26
        compact: true
        iconName: simpleTile.actionIconName
        tooltipText: typeof i18n === "function" ? i18n("Open settings") : "Open settings"
        onClicked: simpleTile.actionTriggered()
    }

    QQC2.ToolTip.visible: (simpleTile.containsMouse || simpleTile.activeFocus) && (simpleTile.detailText.length > 0 || simpleTile.footerText.length > 0)
    QQC2.ToolTip.text: simpleTile.title + (simpleTile.subtitle.length > 0 ? " - " + simpleTile.subtitle : "") + (simpleTile.detailText.length > 0 ? "\n" + simpleTile.detailText : "")
    QQC2.ToolTip.delay: 350
}
