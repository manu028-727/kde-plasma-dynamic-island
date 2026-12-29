import QtQuick
import ".."
import "../system/DeviceKind.js" as DeviceKind
import "../theme"

// What waits for which device, what to do about it, and a way out.
Item {
    id: page

    required property var app
    required property int rowHeight
    readonly property var outbox: app.outbox
    // Kept while the view fades out.
    property var shown: []

    function keep() {
        if (outbox.waiting.length > 0)
            shown = outbox.waiting.slice(0, 4);

    }

    Component.onCompleted: keep()

    Connections {
        function onWaitingChanged() {
            page.keep();
        }

        target: page.outbox
    }

    Column {
        x: Theme.padding
        y: Theme.px(10)
        width: parent.width - 2 * Theme.padding

        Repeater {
            model: page.shown

            Item {
                id: row

                required property var modelData
                readonly property bool mobile: DeviceKind.isMobile(page.app.kdeConnect.deviceById(modelData.deviceId)?.type ?? "")
                readonly property string what: i18nc("2 files, until 14:15", "%1, until %2", page.outbox.titleFor(modelData.content), Qt.locale().toString(new Date(modelData.until), Qt.locale().timeFormat(Locale.ShortFormat)))

                width: parent.width
                height: page.rowHeight
                Accessible.role: Accessible.Grouping
                Accessible.name: title.text
                Accessible.description: what

                Ring {
                    id: ring

                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.px(40)
                    height: width
                    thickness: Theme.px(3)
                    value: page.outbox.timeLeft(row.modelData)
                    color: Theme.sand

                    Glyph {
                        anchors.centerIn: parent
                        name: page.outbox.glyphFor(row.modelData.content)
                        size: Theme.px(18)
                        color: Theme.sand
                    }
                }

                Column {
                    anchors.left: ring.right
                    anchors.leftMargin: Theme.px(12)
                    anchors.right: cancel.left
                    anchors.rightMargin: Theme.px(10)
                    anchors.verticalCenter: parent.verticalCenter

                    PlasmaLabel {
                        id: title

                        width: parent.width
                        // It only runs there while somebody uses it.
                        text: row.mobile ? i18n("Open KDE Connect on %1", row.modelData.name) : i18n("Waiting for %1", row.modelData.name)
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.pixelSize: Theme.fontTitle
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }

                    PlasmaLabel {
                        width: parent.width
                        text: row.what
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontBody
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                }

                IslandButton {
                    id: cancel

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: "close"
                    tooltipText: i18n("Don't send")
                    Accessible.description: row.modelData.name
                    onClicked: page.outbox.cancel(row.modelData.deviceId)
                }
            }
        }
    }
}
