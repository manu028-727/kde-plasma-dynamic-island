import QtQuick
import ".."
import "../theme"

// The open notification, or the message that sums up several.
Item {
    id: page

    required property var app
    required property var activity
    readonly property var notifications: app.notifications
    readonly property var content: activity.content
    readonly property bool summing: activity.summing
    readonly property var answer: content.answer
    // Three fit, and the answer comes first.
    readonly property var buttons: summing ? [] : (answer ? [{
            "answer": true,
            "label": answer.label
        }] : []).concat(content.buttons).slice(0, 3)
    // Of the part above the buttons.
    readonly property real textHeight: height - (buttons.length > 0 ? Theme.px(38) : 0)
    property bool replying: false

    opacity: activity.presence

    // The notification is held, and nothing else opens meanwhile.
    function beginReply() {
        field.text = notifications.draftKey === content.key ? notifications.draft : "";
        replying = true;
        app.island.typing = true;
        app.island.takeKeyboard();
        field.forceActiveFocus();
    }

    function endReply() {
        if (!replying)
            return ;

        replying = false;
        app.island.typing = false;
    }

    function send() {
        const text = field.text.trim();
        if (text.length === 0)
            return ;

        const row = content.row;
        field.text = "";
        endReply();
        notifications.reply(row, text);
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

    NewsExpanded {
        anchors.fill: parent
        visible: page.summing
        glyph: "bell"
        title: page.app.turns.summaryTitle
        subtitle: page.app.turns.summaryText
        accent: Theme.sand
    }

    // It opens the list they are all in.
    MouseArea {
        anchors.fill: parent
        enabled: page.summing
        onClicked: page.app.showNotifications()
    }

    NotificationVisual {
        id: visual

        visible: !page.summing
        anchors.left: parent.left
        anchors.leftMargin: Theme.padding
        y: (page.textHeight - height) / 2
        width: Theme.px(44)
        height: Theme.px(44)
        radius: Theme.radiusPicture
        source: page.content.picture ?? page.content.icon
        isPicture: page.content.picture !== null
    }

    Column {
        visible: !page.summing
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
                text: page.content.appName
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
                color: page.content.accent
            }
        }

        PlasmaLabel {
            width: parent.width
            height: Theme.line(19)
            text: page.content.title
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
            text: page.content.body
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
                onClicked: modelData.answer ? page.beginReply() : modelData.name === "" ? page.notifications.open(page.content.row) : page.notifications.invoke(page.content.row, modelData.name)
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
            page.notifications.draftKey = page.content.key;
        }
        onAccepted: page.send()
        onCanceled: {
            page.endReply();
            // So that the next Esc reaches the island.
            page.forceActiveFocus();
        }
    }
}
