import QtQuick
import QtQuick.Controls as QQC2
import ".."
import "../theme"

// Who is logged in, how long the computer has been on, and the ways to leave: as many of them as
// there is room for, and all of them in the menu.
Item {
    id: tile

    required property var app
    readonly property var session: app.session
    readonly property bool usable: !app.layout.editing

    // A single column.
    readonly property bool narrow: width < Theme.px(92)
    // All ways to leave have a button of their own.
    readonly property bool roomy: width >= Theme.px(210) && height >= Theme.px(140)
    // The name is below the picture, because it has no room beside it.
    readonly property bool stacked: !narrow && width < Theme.px(210) && height >= Theme.px(90)
    readonly property bool low: height < Theme.px(60)
    readonly property bool showsButton: narrow ? height >= Theme.px(96) : height >= Theme.px(36)
    readonly property int edge: narrow ? Theme.px(10) : low ? Theme.px(6) : roomy || stacked ? Theme.tilePadding : Theme.px(16)
    readonly property int faceSize: Math.max(Theme.px(24), Math.min(stacked ? Theme.px(36) : roomy ? Theme.px(48) : Theme.px(56), height - 2 * (low ? Theme.px(6) : Theme.px(12)), width - Theme.px(16)))
    readonly property int buttonSize: Math.min(stacked ? Theme.px(28) : Theme.px(36), width - Theme.px(16), height - Theme.px(12))
    readonly property int buttonGap: Theme.px(low || stacked ? 4 : 8)

    readonly property string userName: session.userName || i18n("User")
    readonly property string hostName: session.hostName || i18n("KDE Plasma")

    // The most wanted first.
    readonly property var ways: [
        {
            "how": "lock",
            "glyph": "lock",
            "text": i18n("Lock")
        },
        {
            "how": "sleep",
            "glyph": "moon",
            "text": i18n("Sleep")
        },
        {
            "how": "logout",
            "glyph": "logout",
            "text": i18n("Log out")
        },
        {
            "how": "restart",
            "glyph": "refresh",
            "text": i18n("Restart")
        },
        {
            "how": "shutdown",
            "glyph": "power",
            "text": i18n("Shut down"),
            "color": Theme.coral
        }
    ].filter((way) => session.can[way.how]).map((way) => Object.assign(way, {
        "run": () => session.leave(way.how)
    }))

    // Beside the button for the menu: those that leave the name as it is, or fit below the face.
    readonly property int spare: narrow ? height - faceSize - 3 * edge : stacked ? width - faceSize - 2 * edge - Theme.px(8) : width - face.x - faceSize - Theme.px(12) - name.implicitWidth - Theme.px(10) - edge
    readonly property var shortcuts: showsButton && !roomy ? ways.slice(0, Math.max(0, Math.min(3, Math.floor((spare - buttonSize) / (buttonSize + buttonGap))))) : []

    Accessible.role: Accessible.Grouping
    Accessible.name: [userName, hostName, session.runningText].filter((text) => text.length > 0).join(". ")

    Artwork {
        id: face

        x: tile.narrow ? (tile.width - width) / 2 : tile.edge
        y: tile.narrow && tile.showsButton || tile.stacked || tile.roomy ? tile.edge : (tile.height - height) / 2
        width: tile.faceSize
        height: width
        source: tile.session.face
        glyph: "user"

        // The button doesn't fit, so the picture opens the menu.
        MouseArea {
            anchors.fill: parent
            enabled: !tile.showsButton && tile.usable
            onClicked: menu.popup()
        }
    }

    Column {
        visible: !tile.narrow && width > Theme.px(30)
        x: tile.stacked ? tile.edge : face.x + face.width + (tile.low ? Theme.px(8) : Theme.px(12))
        y: tile.stacked ? tile.height - height - tile.edge + Theme.px(2) : face.y + (face.height - height) / 2
        width: (tile.stacked ? tile.width - tile.edge : (tile.roomy ? corner.x : buttons.x) - Theme.px(8)) - x
        spacing: tile.low ? 0 : 1

        PlasmaLabel {
            id: name

            width: parent.width
            text: tile.userName
            textFormat: Text.PlainText
            color: Theme.text
            font.pixelSize: tile.low || tile.stacked ? Theme.fontBody : Theme.fontLarge
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        Quiet {
            visible: tile.height >= Theme.line(31) + Theme.px(4)
            text: tile.hostName
        }

        Quiet {
            visible: !tile.low && (!tile.stacked || tile.height >= Theme.px(130)) && text.length > 0
            text: running.advanceWidth <= width ? tile.session.runningText : tile.session.runningTextShort
        }
    }

    TextMetrics {
        id: running

        font.family: name.font.family
        font.pixelSize: Theme.fontSmall
        text: tile.session.runningText
    }

    component Quiet: PlasmaLabel {
        width: parent.width
        textFormat: Text.PlainText
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
        elide: Text.ElideRight
        maximumLineCount: 1
    }

    Grid {
        id: buttons

        visible: tile.showsButton && !tile.roomy
        x: tile.narrow ? (tile.width - width) / 2 : tile.width - width - tile.edge
        y: tile.narrow ? tile.height - height - tile.edge : tile.stacked ? face.y + (face.height - height) / 2 : (tile.height - height) / 2
        columns: tile.narrow ? 1 : 4
        spacing: tile.buttonGap

        Repeater {
            model: tile.shortcuts.length

            IslandButton {
                required property int index
                readonly property var way: tile.shortcuts[index] ?? null

                size: tile.buttonSize
                glyph: way?.glyph ?? ""
                tooltipText: way?.text ?? ""
                enabled: tile.usable
                onClicked: way.run()
            }
        }

        IslandButton {
            id: power

            size: tile.buttonSize
            glyph: "power"
            glyphColor: Theme.coral
            enabled: tile.usable
            tooltipText: i18n("Power options")
            onClicked: menu.popup(power, 0, power.height + Theme.px(4))
        }
    }

    TileActions {
        id: corner

        visible: tile.roomy
        anchors.right: parent.right
        anchors.rightMargin: Theme.px(8)
        anchors.verticalCenter: face.verticalCenter
        actions: [
            {
                "glyph": "palette",
                "text": i18n("Appearance"),
                "enabled": tile.usable,
                "run": () => tile.session.openSettings("appearance")
            },
            {
                "glyph": "settings",
                "text": i18n("System Settings"),
                "enabled": tile.usable,
                "run": () => tile.session.openSettings("all")
            },
            {
                "glyph": "more",
                "text": i18n("Power options"),
                "enabled": tile.usable,
                "run": () => menu.popup(corner, 0, corner.height + Theme.px(4))
            }
        ]
    }

    ChoiceGrid {
        visible: tile.roomy
        enabled: tile.usable
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: face.bottom
        anchors.bottom: parent.bottom
        anchors.margins: Theme.tilePadding
        choices: tile.roomy ? tile.ways : []
    }

    // Also for a right click, see ControlCenterPage.qml.
    function openMenu() {
        menu.popup();
    }

    QQC2.Menu {
        id: menu

        onAboutToShow: tile.app.island.menuOpen = true
        onAboutToHide: tile.app.island.menuOpen = false

        Way {
            how: "lock"
            text: i18n("Lock")
            icon.name: "system-lock-screen"
        }

        Way {
            how: "switchUser"
            text: i18n("Switch user")
            icon.name: "system-switch-user"
        }

        Way {
            how: "logout"
            text: i18n("Log out")
            icon.name: "system-log-out"
        }

        QQC2.MenuSeparator {
        }

        Way {
            how: "sleep"
            text: i18n("Sleep")
            icon.name: "system-suspend"
        }

        Way {
            how: "hibernate"
            text: i18n("Hibernate")
            icon.name: "system-suspend-hibernate"
        }

        Way {
            how: "restart"
            text: i18n("Restart")
            icon.name: "system-reboot"
        }

        Way {
            how: "shutdown"
            text: i18n("Shut down")
            icon.name: "system-shutdown"
        }

        QQC2.MenuSeparator {
        }

        PlasmaMenuItem {
            text: i18n("User settings")
            icon.name: "system-users"
            onTriggered: tile.session.openSettings("user")
        }

        PlasmaMenuItem {
            text: i18n("Edit tiles")
            icon.name: "document-edit"
            onTriggered: tile.app.layout.beginEdit()
        }
    }

    // Only what this computer can do.
    component Way: PlasmaMenuItem {
        required property string how

        visible: tile.session.can[how]
        height: visible ? implicitHeight : 0
        onTriggered: tile.session.leave(how)
    }
}
