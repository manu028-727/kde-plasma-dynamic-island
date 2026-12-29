import QtQuick
import ".."
import "../theme"

// A field for each device. The fields are large and right below the pill, where the pointer
// already is.
Item {
    id: page

    required property var app
    required property int columns
    required property int targetHeight
    readonly property var outbox: app.outbox
    readonly property bool choosing: outbox.phase === "choosing"
    // They stay while the view fades out.
    property var targets: []
    property string heading: ""

    function keep() {
        if (outbox.phase === "")
            return ;

        targets = outbox.targets;
        const device = app.kdeConnect.deviceById(outbox.aimedAt);
        const name = outbox.nameOf(outbox.aimedAt);
        if (choosing && outbox.content)
            heading = i18nc("files, a link or a text", "Send %1 to…", outbox.wordsFor(outbox.content));
        else if (name === "")
            heading = i18n("Send to…");
        else if (device?.reachable)
            heading = i18n("Send to %1", name);
        else
            heading = i18n("Send to %1 once it is there", name);
    }

    Component.onCompleted: keep()

    Connections {
        function onPhaseChanged() {
            page.keep();
        }

        function onAimedAtChanged() {
            page.keep();
        }

        function onContentChanged() {
            page.keep();
        }

        target: page.outbox
    }

    PlasmaLabel {
        id: title

        x: Theme.padding
        y: Theme.px(16)
        width: parent.width - 2 * Theme.padding
        height: Theme.line(20)
        text: page.heading
        textFormat: Text.PlainText
        color: Theme.text
        font.pixelSize: Theme.fontTitle
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideMiddle
        maximumLineCount: 1
    }

    Grid {
        x: Theme.padding
        y: title.y + title.height + Theme.px(12)
        width: parent.width - 2 * Theme.padding
        columns: page.columns
        spacing: Theme.gap

        Repeater {
            model: page.targets

            SendTarget {
                required property var modelData

                width: (parent.width - (page.columns - 1) * Theme.gap) / page.columns
                height: page.targetHeight
                app: page.app
                target: modelData
                aimed: page.outbox.aimedAt === modelData.deviceId
                clickable: page.choosing
            }
        }
    }
}
