import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."
import "../theme"

MouseArea {
    id: kdeTile

    required property var app
    readonly property var kdeConnect: app.kdeConnect
    readonly property var devices: kdeConnect.devices.slice(0, rowLimit)
    readonly property int totalDevices: kdeConnect.devices.length
    readonly property int reachableDevices: kdeConnect.reachableCount
    readonly property bool hasDevices: totalDevices > 0
    readonly property bool iconOnly: width < 92 || height < 54
    readonly property bool compact: width < 160 || height < 110
    readonly property bool detailed: width >= 220 && height >= 145
    readonly property int rowLimit: compact ? 1 : Math.max(1, Math.floor((height - 54) / 44))

    hoverEnabled: true
    enabled: !app.layout.editing
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: "KDE Connect"
    Accessible.description: kdeConnect.summary
    Accessible.onPressAction: app.session.openSettings("kdeconnect")
    Keys.onSpacePressed: app.session.openSettings("kdeconnect")
    Keys.onReturnPressed: app.session.openSettings("kdeconnect")
    Keys.onEnterPressed: app.session.openSettings("kdeconnect")
    onPressed: kdeTile.forceActiveFocus()
    onClicked: app.session.openSettings("kdeconnect")

    Rectangle {
        anchors.fill: parent
        radius: Math.min(Theme.radiusCard, Math.min(width, height) / 2)
        color: kdeTile.pressed ? Theme.tilePressed : kdeTile.containsMouse ? Theme.tileHover : kdeTile.hasDevices ? Theme.tileActive : Theme.tile
        border.color: kdeTile.activeFocus ? Theme.focus : kdeTile.hasDevices && !kdeTile.iconOnly ? Qt.alpha(Theme.blue, 0.42) : Theme.edge
        border.width: 1
    }

    ColumnLayout {
        visible: !kdeTile.iconOnly
        anchors.fill: parent
        anchors.margins: Theme.paddingTile
        spacing: 7

        RowLayout {
            Layout.fillWidth: true
            spacing: 7

            Kirigami.Icon {
                Layout.preferredWidth: 19
                Layout.preferredHeight: 19
                source: "kdeconnect"
                color: kdeTile.reachableDevices > 0 ? Theme.blue : kdeTile.hasDevices ? Theme.focus : Theme.textMuted
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: -1

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: i18n("KDE Connect")
                    color: Theme.text
                    font.pixelSize: Theme.fontLabel
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: kdeTile.reachableDevices > 0 ? i18np("%1 reachable device", "%1 reachable devices", kdeTile.reachableDevices) : kdeTile.kdeConnect.summary
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }

            IslandButton {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                iconName: "view-refresh"
                tooltipText: i18n("Refresh devices")
                compact: true
                onClicked: kdeTile.kdeConnect.search()
            }

            IslandButton {
                visible: !kdeTile.compact
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                iconName: "settings"
                tooltipText: i18n("Open KDE Connect")
                compact: true
                onClicked: app.session.openSettings("kdeconnect")
            }
        }

        Repeater {
            model: kdeTile.devices

            delegate: Rectangle {
                required property var modelData

                Layout.fillWidth: true
                Layout.preferredHeight: kdeTile.detailed ? 42 : 30
                radius: Theme.radiusRow
                color: Theme.card
                border.color: modelData.reachable ? Qt.alpha(Theme.blue, 0.32) : Theme.edge
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 7
                    spacing: 7

                    Rectangle {
                        Layout.preferredWidth: 7
                        Layout.preferredHeight: 7
                        radius: 4
                        color: modelData.reachable ? Theme.green : modelData.paired ? Theme.focus : Theme.textFaint
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: -1

                        PlasmaLabel {
                            Layout.fillWidth: true
                            text: modelData.name
                            color: Theme.text
                            font.pixelSize: Theme.fontBody
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                            maximumLineCount: 1
                        }

                        PlasmaLabel {
                            visible: kdeTile.detailed
                            Layout.fillWidth: true
                            text: modelData.status
                            color: Theme.textMuted
                            font.pixelSize: Theme.fontSmall
                            elide: Text.ElideRight
                            maximumLineCount: 1
                        }
                    }

                    Row {
                        visible: modelData.id.length > 0 && kdeTile.detailed
                        spacing: 5

                        IslandButton {
                            width: 22
                            height: 22
                            iconName: "dialog-information"
                            tooltipText: i18n("Ping device")
                            compact: true
                            onClicked: kdeTile.kdeConnect.send(modelData.id, "ping")
                        }

                        IslandButton {
                            width: 22
                            height: 22
                            iconName: "notifications"
                            tooltipText: i18n("Ring device")
                            compact: true
                            onClicked: kdeTile.kdeConnect.send(modelData.id, "ring")
                        }

                        IslandButton {
                            visible: kdeTile.width >= 285
                            width: 22
                            height: 22
                            iconName: "folder"
                            tooltipText: i18n("Mount files")
                            compact: true
                            onClicked: kdeTile.kdeConnect.send(modelData.id, "mount")
                        }
                    }
                }
            }
        }

        PlasmaLabel {
            visible: !kdeTile.hasDevices
            Layout.fillWidth: true
            Layout.fillHeight: true
            text: i18n("No devices found")
            color: Theme.textFaint
            font.pixelSize: Theme.fontBody
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        PlasmaLabel {
            visible: kdeTile.hasDevices && kdeTile.totalDevices > kdeTile.devices.length
            Layout.fillWidth: true
            text: i18n("+%1 more", kdeTile.totalDevices - kdeTile.devices.length)
            color: Theme.textFaint
            font.pixelSize: Theme.fontSmall
            horizontalAlignment: Text.AlignRight
        }
    }

    Kirigami.Icon {
        visible: kdeTile.iconOnly
        anchors.centerIn: parent
        width: Math.max(20, Math.min(36, parent.width - 14, parent.height - 14))
        height: width
        source: "kdeconnect"
        color: kdeTile.reachableDevices > 0 ? Theme.blue : kdeTile.hasDevices ? Theme.focus : Theme.textMuted
    }

    Rectangle {
        visible: kdeTile.iconOnly && kdeTile.hasDevices
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 7
        width: 8
        height: 8
        radius: 4
        color: kdeTile.reachableDevices > 0 ? Theme.green : Theme.focus
    }

    QQC2.ToolTip.visible: kdeTile.containsMouse || kdeTile.activeFocus
    QQC2.ToolTip.text: kdeTile.hasDevices ? kdeConnect.summary : i18n("No reachable KDE Connect devices")
    QQC2.ToolTip.delay: 350
}
