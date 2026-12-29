import QtQuick
import ".."
import "../theme"

Item {
    id: page

    required property var app
    readonly property var notifications: app.notifications
    readonly property int row: notifications.latest
    readonly property var answer: notifications.replyOf(row)
    // Three fit, and the answer comes first.
    readonly property var buttons: (answer ? [{
            "answer": true,
            "label": answer.label
        }] : []).concat(notifications.actions(row)).slice(0, 3)
    // Of the part above the buttons.
    readonly property real textHeight: height - (buttons.length > 0 ? Theme.px(38) : 0)
    property bool replying: false

    // The notification is held, and nothing else opens meanwhile.
    function beginReply() {
        const id = notifications.idOf(row);
        field.text = notifications.draftId === id ? notifications.draft : "";
        notifications.heldId = id;
        replying = true;
        app.island.typing = true;
        app.island.takeKeyboard();
        field.forceActiveFocus();
    }

    function endReply() {
        if (!replying)
            return ;

        replying = false;
        notifications.heldId = 0;
        app.island.typing = false;
    }

    function send() {
        const text = field.text.trim();
        if (text.length === 0)
            return ;

        const target = row;
        field.text = "";
        endReply();
        notifications.reply(target, text);
    }

    // Closed while something was typed, or the application took the notification back.
    Component.onDestruction: endReply()
    onAnswerChanged: {
        if (!answer)
            endReply();

    }

    Connections {
        function onClosed() {
            page.endReply();
        }

        target: page.app.island
    }

    NotificationVisual {
        id: visual

        anchors.left: parent.left
        anchors.leftMargin: Theme.padding
        y: (page.textHeight - height) / 2
        width: Theme.px(44)
        height: Theme.px(44)
        radius: Theme.radiusPicture
        source: page.app.settings.notificationImagesEnabled ? page.notifications.image(page.row) ?? page.notifications.icon(page.row) : page.notifications.icon(page.row)
        isPicture: page.app.settings.notificationImagesEnabled && page.notifications.image(page.row) !== null
    }

    Column {
        anchors.left: visual.right
        anchors.leftMargin: Theme.px(12)
        anchors.right: parent.right
        anchors.rightMargin: Theme.padding
        y: (page.textHeight - height) / 2
        spacing: Theme.px(3)

        Item {
            width: parent.width
            height: Theme.line(15)

            PlasmaLabel {
                anchors.left: parent.left
                anchors.right: urgent.left
                height: parent.height
                text: page.notifications.appName(page.row)
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
                id: urgent

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.px(7)
                height: Theme.px(7)
                radius: width / 2
                color: page.notifications.accent(page.row)
            }
        }

        PlasmaLabel {
            width: parent.width
            height: Theme.line(19)
            text: page.notifications.title(page.row)
            color: Theme.text
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 1
            verticalAlignment: Text.AlignVCenter
        }

        NotificationBody {
            width: parent.width
            visible: text.length > 0
            text: page.notifications.body(page.row)
            maximumLineCount: page.app.settings.notificationBodyLines
        }
    }

    Row {
        id: buttonRow

        visible: !page.replying
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.padding
        anchors.bottomMargin: Theme.px(14)
        spacing: Theme.px(8)

        Repeater {
            model: page.buttons

            TextButton {
                required property var modelData

                width: (buttonRow.width - (page.buttons.length - 1) * buttonRow.spacing) / page.buttons.length
                text: modelData.label
                onClicked: modelData.answer ? page.beginReply() : page.notifications.invoke(page.row, modelData.name)
            }
        }
    }

    ReplyField {
        id: field

        visible: page.replying
        anchors.fill: buttonRow
        anchors.margins: 0
        hint: page.answer?.hint ?? ""
        onTextChanged: {
            if (!page.replying)
                return ;

            page.notifications.draft = text;
            page.notifications.draftId = page.notifications.heldId;
        }
        onAccepted: page.send()
        onCanceled: {
            page.endReply();
            // So that the next Esc reaches the island.
            page.forceActiveFocus();
        }
    }
}
