import QtQuick
import ".."
import "../system/DeviceKind.js" as DeviceKind
import "../theme"

// One device that something can be dropped on, or that is clicked afterwards.
Rectangle {
    id: field

    required property var app
    // { deviceId, name, type }
    required property var target
    property bool aimed: false
    property bool clickable: false
    readonly property var device: app.kdeConnect.deviceById(target.deviceId)
    readonly property bool there: device?.reachable ?? false
    readonly property int charge: device ? app.kdeConnect.chargeOf(device) : -1
    readonly property bool lit: aimed || clickable && (mouse.containsMouse || activeFocus)

    function choose() {
        app.outbox.choose(target.deviceId);
    }

    radius: Theme.radiusPicture
    color: aimed ? Qt.tint(Theme.tileHover, Qt.alpha(Theme.accent, 0.28)) : mouse.pressed ? Theme.raised : mouse.containsMouse ? Theme.tilePressed : Theme.tileHover
    border.color: lit ? Theme.accent : "transparent"
    border.width: 2
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: i18n("Send to %1", target.name)
    Accessible.description: detail.text
    Accessible.onPressAction: choose()
    Keys.enabled: clickable
    Keys.onSpacePressed: choose()
    Keys.onReturnPressed: choose()
    Keys.onEnterPressed: choose()

    Behavior on color {
        ColorAnimation {
            duration: Theme.quickDuration
        }
    }

    // How full its battery is, as in the KDE Connect tile.
    Ring {
        id: ring

        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.px(12)
        width: Theme.px(42)
        height: width
        thickness: Theme.px(3)
        value: Math.max(0, field.charge) / 100
        color: !field.there ? Theme.textFaint : field.charge <= 15 && !field.device.charging ? Theme.coral : field.device.charging ? Theme.mint : Theme.progress
        scale: field.aimed ? 1.1 : 1

        Behavior on scale {
            NumberAnimation {
                duration: Theme.quickDuration
                easing.type: Easing.OutQuad
            }
        }

        Glyph {
            anchors.centerIn: parent
            name: DeviceKind.glyph(field.target.type)
            size: Theme.px(20)
            color: field.there ? Theme.text : Theme.textMuted
        }
    }

    PlasmaLabel {
        id: label

        anchors.top: ring.bottom
        anchors.topMargin: Theme.px(6)
        x: Theme.px(6)
        width: parent.width - 2 * x
        height: Theme.line(16)
        text: field.target.name
        textFormat: Text.PlainText
        Accessible.ignored: true
        color: field.there || field.aimed ? Theme.text : Theme.textSoft
        font.pixelSize: Theme.fontBody
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        maximumLineCount: 1
    }

    PlasmaLabel {
        id: detail

        anchors.top: label.bottom
        x: Theme.px(6)
        width: parent.width - 2 * x
        height: Theme.line(15)
        text: field.there ? field.app.kdeConnect.stateOf(field.device) : i18nc("files, to a phone that isn't there yet", "Sent later")
        Accessible.ignored: true
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        maximumLineCount: 1
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        enabled: field.clickable
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: field.choose()
    }

    DropCatcher {
        anchors.fill: parent
        outbox: field.app.outbox
        deviceId: field.target.deviceId
    }
}
