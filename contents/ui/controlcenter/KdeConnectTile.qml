import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."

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
        radius: Math.min(18, Math.min(width, height) / 2)
        color: kdeTile.pressed ? "#242630" : kdeTile.containsMouse ? "#1a1b24" : kdeTile.hasDevices ? "#171821" : "#15161d"
        border.color: kdeTile.activeFocus ? "#8e8eff" : kdeTile.hasDevices && !kdeTile.iconOnly ? Qt.rgba(0.35, 0.78, 0.98, 0.42) : "#2a2b35"
        border.width: 1
    }

    ColumnLayout {
        visible: !kdeTile.iconOnly
        anchors.fill: parent
        anchors.margins: 10
        spacing: 7

        RowLayout {
            Layout.fillWidth: true
            spacing: 7

            Kirigami.Icon {
                Layout.preferredWidth: 19
                Layout.preferredHeight: 19
                source: "kdeconnect"
                color: kdeTile.reachableDevices > 0 ? "#5ac8fa" : kdeTile.hasDevices ? "#8e8eff" : "#8f9099"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: -1

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: i18n("KDE Connect")
                    color: "#f8f8fb"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                PlasmaLabel {
                    Layout.fillWidth: true
                    text: kdeTile.reachableDevices > 0 ? i18np("%1 reachable device", "%1 reachable devices", kdeTile.reachableDevices) : kdeTile.kdeConnect.summary
                    color: "#8f9099"
                    font.pixelSize: 9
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
                radius: 12
                color: "#11121a"
                border.color: modelData.reachable ? Qt.rgba(0.35, 0.78, 0.98, 0.32) : "#242631"
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 7
                    spacing: 7

                    Rectangle {
                        Layout.preferredWidth: 7
                        Layout.preferredHeight: 7
                        radius: 4
                        color: modelData.reachable ? "#34c759" : modelData.paired ? "#8e8eff" : "#777884"
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: -1

                        PlasmaLabel {
                            Layout.fillWidth: true
                            text: modelData.name
                            color: "#f4f4f8"
                            font.pixelSize: 10
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                            maximumLineCount: 1
                        }

                        PlasmaLabel {
                            visible: kdeTile.detailed
                            Layout.fillWidth: true
                            text: modelData.status
                            color: "#8f9099"
                            font.pixelSize: 9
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
            color: "#777884"
            font.pixelSize: 10
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        PlasmaLabel {
            visible: kdeTile.hasDevices && kdeTile.totalDevices > kdeTile.devices.length
            Layout.fillWidth: true
            text: i18n("+%1 more", kdeTile.totalDevices - kdeTile.devices.length)
            color: "#777884"
            font.pixelSize: 9
            horizontalAlignment: Text.AlignRight
        }
    }

    Kirigami.Icon {
        visible: kdeTile.iconOnly
        anchors.centerIn: parent
        width: Math.max(20, Math.min(36, parent.width - 14, parent.height - 14))
        height: width
        source: "kdeconnect"
        color: kdeTile.reachableDevices > 0 ? "#5ac8fa" : kdeTile.hasDevices ? "#8e8eff" : "#8f9099"
    }

    Rectangle {
        visible: kdeTile.iconOnly && kdeTile.hasDevices
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 7
        width: 8
        height: 8
        radius: 4
        color: kdeTile.reachableDevices > 0 ? "#34c759" : "#8e8eff"
    }

    QQC2.ToolTip.visible: kdeTile.containsMouse || kdeTile.activeFocus
    QQC2.ToolTip.text: kdeTile.hasDevices ? kdeConnect.summary : i18n("No reachable KDE Connect devices")
    QQC2.ToolTip.delay: 350
}
