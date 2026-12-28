import QtQuick
import QtQuick.Controls as QQC2
import ".."
import "../theme"

// Who is logged in, and the ways to leave.
Item {
    id: tile

    required property var app
    readonly property var session: app.session
    readonly property bool narrow: width < Theme.px(92)
    readonly property bool roomy: width >= Theme.px(210) && height >= Theme.px(140)
    readonly property bool showsButton: narrow ? height >= Theme.px(96) : width >= Theme.px(92) && height >= Theme.px(44)
    readonly property int faceSize: Math.max(Theme.px(24), Math.min(Theme.px(44), height - Theme.px(16), width - Theme.px(16)))

    Accessible.role: Accessible.Grouping
    Accessible.name: (session.userName || i18n("User")) + ". " + (session.hostName || i18n("KDE Plasma"))

    Artwork {
        id: face

        x: tile.narrow ? (tile.width - width) / 2 : tile.height < Theme.px(60) ? Theme.px(8) : Theme.tilePadding + Theme.px(2)
        y: tile.narrow && tile.showsButton ? Theme.px(10) : tile.roomy ? Theme.tilePadding + Theme.px(2) : (tile.height - height) / 2
        width: tile.faceSize
        height: width
        source: tile.session.face
        glyph: "user"

        // The button doesn't fit, so the picture opens the menu.
        MouseArea {
            anchors.fill: parent
            enabled: !tile.showsButton && !tile.app.layout.editing
            onClicked: menu.popup()
        }
    }

    Column {
        visible: !tile.narrow && width > Theme.px(30)
        anchors.left: face.right
        anchors.leftMargin: Theme.px(12)
        anchors.right: power.visible ? power.left : parent.right
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: face.verticalCenter

        PlasmaLabel {
            width: parent.width
            text: tile.session.userName || i18n("User")
            color: Theme.text
            font.pixelSize: tile.height < 60 ? Theme.fontBody : Theme.fontTitle
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        PlasmaLabel {
            width: parent.width
            visible: tile.height >= Theme.px(60)
            text: tile.session.hostName || i18n("KDE Plasma")
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    IslandButton {
        id: power

        visible: tile.showsButton
        x: tile.narrow ? (tile.width - width) / 2 : tile.width - width - (tile.height < Theme.px(60) ? Theme.px(6) : Theme.tilePadding)
        y: tile.narrow ? tile.height - height - Theme.px(10) : face.y + (face.height - height) / 2
        size: Math.min(Theme.px(36), tile.width - Theme.px(16), tile.height - Theme.px(12))
        glyph: "power"
        enabled: !tile.app.layout.editing
        tooltipText: i18n("Power options")
        onClicked: menu.popup(power, 0, power.height + Theme.px(4))
    }

    Row {
        visible: tile.roomy
        x: Theme.tilePadding
        y: tile.height - height - Theme.tilePadding
        spacing: Theme.px(8)

        Repeater {
            model: [
                {
                    "glyph": "lock",
                    "text": i18n("Lock"),
                    "run": () => tile.session.leave("lock")
                },
                {
                    "glyph": "moon",
                    "text": i18n("Sleep"),
                    "run": () => tile.session.leave("sleep")
                },
                {
                    "glyph": "palette",
                    "text": i18n("Appearance"),
                    "run": () => tile.session.openSettings("appearance")
                },
                {
                    "glyph": "settings",
                    "text": i18n("System Settings"),
                    "run": () => tile.session.openSettings("all")
                }
            ]

            IslandButton {
                required property var modelData

                size: Theme.px(36)
                glyph: modelData.glyph
                enabled: !tile.app.layout.editing
                tooltipText: modelData.text
                onClicked: modelData.run()
            }
        }
    }

    QQC2.Menu {
        id: menu

        onAboutToShow: tile.app.island.menuOpen = true
        onAboutToHide: tile.app.island.menuOpen = false

        PlasmaMenuItem {
            text: i18n("Lock")
            icon.name: "system-lock-screen"
            onTriggered: tile.session.leave("lock")
        }

        PlasmaMenuItem {
            text: i18n("Logout")
            icon.name: "system-log-out"
            onTriggered: tile.session.leave("logout")
        }

        PlasmaMenuItem {
            text: i18n("Sleep")
            icon.name: "system-suspend"
            onTriggered: tile.session.leave("sleep")
        }

        PlasmaMenuItem {
            text: i18n("Hibernate")
            icon.name: "system-suspend-hibernate"
            onTriggered: tile.session.leave("hibernate")
        }

        QQC2.MenuSeparator {
        }

        PlasmaMenuItem {
            text: i18n("Reboot")
            icon.name: "system-reboot"
            onTriggered: tile.session.leave("reboot")
        }

        PlasmaMenuItem {
            text: i18n("Shutdown")
            icon.name: "system-shutdown"
            onTriggered: tile.session.leave("shutdown")
        }
    }
}
