import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

MouseArea {
    id: networkList

    required property var app
    readonly property var networkStatus: app.network.overview
    readonly property bool compact: width < 150 || height < 86
    readonly property bool iconOnly: width < 96 || height < 58
    readonly property bool detailed: width >= 190 && height >= 112

    hoverEnabled: true
    enabled: !app.layout.editing
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: networkList.networkStatus.title + " " + networkList.networkStatus.summary
    Accessible.description: networkList.networkStatus.detail
    Accessible.onPressAction: app.session.openSettings("network")
    Keys.onSpacePressed: app.session.openSettings("network")
    Keys.onReturnPressed: app.session.openSettings("network")
    Keys.onEnterPressed: app.session.openSettings("network")
    onPressed: networkList.forceActiveFocus()
    onClicked: app.session.openSettings("network")

    Rectangle {
        anchors.fill: parent
        radius: Math.min(Theme.radiusCard, Math.min(width, height) / 2)
        color: networkList.pressed ? Theme.tilePressed : networkList.containsMouse ? Theme.tileHover : networkList.networkStatus.connected ? Theme.tileActive : Theme.tile
        border.color: networkList.activeFocus ? Theme.focus : networkList.networkStatus.connected && !networkList.iconOnly ? Qt.alpha(Theme.blue, 0.36) : Theme.edge
        border.width: 1
    }

    ColumnLayout {
        visible: !networkList.iconOnly
        anchors.fill: parent
        anchors.margins: Theme.paddingTile
        spacing: 5

        RowLayout {
            Layout.fillWidth: true
            spacing: 7
            Kirigami.Icon {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                source: networkList.networkStatus.icon
                color: networkList.networkStatus.connected ? Theme.blue : Theme.textMuted
            }
            PlasmaLabel {
                Layout.fillWidth: true
                text: networkList.networkStatus.title
                textFormat: Text.PlainText
                color: Theme.text
                font.pixelSize: Theme.fontLabel
                font.weight: Font.Bold
                elide: Text.ElideRight
            }
            PlasmaLabel {
                visible: networkList.width >= 156 && networkList.networkStatus.signal >= 0
                text: networkList.networkStatus.signal + "%"
                color: Theme.blue
                font.pixelSize: Theme.fontBody
                font.weight: Font.Bold
            }
            IslandButton {
                visible: !networkList.compact
                enabled: networkList.enabled
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                iconName: "view-refresh"
                tooltipText: typeof i18n === "function" ? i18n("Refresh network status") : "Refresh network status"
                compact: true
                onClicked: networkList.app.network.refresh()
            }
            IslandButton {
                visible: !networkList.compact && networkList.width >= 230
                enabled: networkList.enabled
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                iconName: "settings"
                tooltipText: typeof i18n === "function" ? i18n("Network settings") : "Network settings"
                compact: true
                onClicked: networkList.app.session.openSettings("network")
            }
        }

        PlasmaLabel {
            Layout.fillWidth: true
            text: networkList.networkStatus.summary
            textFormat: Text.PlainText
            color: Theme.text
            font.pixelSize: networkList.compact ? Theme.fontBody : Theme.fontTitle
            font.weight: Font.Bold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            visible: networkList.detailed
            Layout.fillWidth: true
            text: networkList.networkStatus.detailLine
            textFormat: Text.PlainText
            color: Theme.textMuted
            font.pixelSize: Theme.fontBody
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        Item {
            visible: networkList.detailed
            Layout.fillHeight: true
        }

        RowLayout {
            visible: networkList.detailed
            Layout.fillWidth: true
            spacing: 6

            Rectangle {
                Layout.preferredWidth: 7
                Layout.preferredHeight: 7
                radius: 4
                color: networkList.networkStatus.connected ? Theme.green : Theme.red
            }

            PlasmaLabel {
                Layout.fillWidth: true
                text: networkList.networkStatus.footer
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }
    }

    Kirigami.Icon {
        visible: networkList.iconOnly
        anchors.centerIn: parent
        width: Math.max(20, Math.min(36, parent.width - 14, parent.height - 14))
        height: width
        source: networkList.networkStatus.icon
        color: networkList.networkStatus.connected ? Theme.blue : Theme.textMuted
    }

    QQC2.ToolTip {
        id: networkToolTip

        visible: networkList.containsMouse || networkList.activeFocus
        text: networkList.networkStatus.detail
        delay: 350
        contentItem: PlasmaLabel {
            text: networkToolTip.text
            textFormat: Text.PlainText
            color: networkToolTip.palette.toolTipText
            wrapMode: Text.Wrap
        }
    }
}
