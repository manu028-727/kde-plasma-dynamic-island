import QtQuick
import org.kde.kirigami as Kirigami
import ".."
import "../system"
import "../system/NotificationRules.js" as Rules
import "../theme"

// The notification whose turn it is, or a critical one that nobody has dismissed yet.
ActivityProvider {
    id: provider

    required property var app
    readonly property var notifications: app.notifications
    readonly property var turns: app.turns
    readonly property NotificationContent content: NotificationContent {
        center: provider.notifications
        withPictures: provider.app.settings.notificationImagesEnabled
    }
    // Several in one message. Stays as it was while that fades out.
    property bool summing: false
    readonly property bool hasButtons: !summing && (content.buttons.length > 0 || content.answer !== null)
    readonly property int urgentCount: turns.pinned.length

    // One after the other: what is open fades out before the next one takes its place.
    property real presence: 1
    readonly property string currentKey: turns.key

    // The next one is there.
    signal turned()

    function takeKey() {
        content.key = currentKey === Rules.SUMMARY ? "" : currentKey;
        if (currentKey !== "")
            summing = currentKey === Rules.SUMMARY;

    }

    onCurrentKeyChanged: {
        // Also if the island has just begun to close: the next one calls it back.
        const stays = app.island.view === "notice" && (app.island.goal === "notice" || turns.queue.now !== "");
        if (stays && currentKey !== "" && Theme.animated) {
            turning.restart();
            return ;
        }
        turning.stop();
        takeKey();
        // While it closes, it stays as it is.
        if (currentKey !== "")
            presence = 1;

    }

    readonly property SequentialAnimation turning: SequentialAnimation {
        NumberAnimation {
            target: provider
            property: "presence"
            to: 0
            duration: Theme.fadeOutDuration
            easing.type: Easing.InOutQuad
        }

        ScriptAction {
            script: {
                provider.takeKey();
                provider.turned();
            }
        }

        NumberAnimation {
            target: provider
            property: "presence"
            to: 1
            duration: Theme.fadeInDuration
            easing.type: Easing.InOutQuad
        }
    }

    // At once, also while the text still follows.
    readonly property bool critical: currentKey === "" ? !summing && content.critical : turns.isCritical(currentKey)

    key: "notice"
    active: app.settings.notificationActivityEnabled && turns.key !== ""
    priority: critical ? 400 : 200
    // It stays in the pill until it is dismissed, unlike the others.
    lasts: critical && turns.queue.now === ""
    title: summing ? turns.summaryTitle : content.title
    subtitle: summing ? turns.summaryText : content.body
    accent: summing ? Theme.sand : content.accent
    // NotificationTurns.qml measures the time.
    keepsTime: true
    dismissable: !summing && content.closable
    visualComponent: Component {
        NotificationVisual {
            // Scripts have no icon, but may have sent a picture.
            readonly property bool showsPicture: provider.content.appIcon === "notifications" && provider.content.picture !== null

            source: provider.summing ? "notifications" : showsPicture ? provider.content.picture : provider.content.appIcon
            isPicture: !provider.summing && showsPicture
        }
    }
    trailingWidth: urgentCount > 1 ? Math.max(Theme.px(18), Math.ceil(countMetrics.advanceWidth) + Theme.px(11)) : Theme.px(7)
    trailingComponent: Component {
        Item {
            Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: provider.urgentCount > 1 ? Theme.px(18) : width
                radius: height / 2
                color: provider.accent

                PlasmaLabel {
                    anchors.centerIn: parent
                    visible: provider.urgentCount > 1
                    text: provider.urgentCount
                    color: Theme.ink
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.Bold
                }
            }
        }
    }
    // Tall enough for the text, up to the number of lines in the settings.
    expandedSize: summing ? Qt.size(Theme.px(360), Theme.px(76)) : Qt.size(Theme.px(360), Math.max(Theme.px(76), Theme.px(33) + Theme.line(15) + Theme.line(19) + (body.text.length > 0 ? Theme.px(3) + Math.min(body.lineCount, body.maximumLineCount) * body.lineHeight : 0)) + (hasButtons ? Theme.px(38) : 0))
    expandedComponent: Component {
        NotificationExpanded {
            app: provider.app
            activity: provider
        }
    }

    readonly property TextMetrics countMetrics: TextMetrics {
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Theme.fontSmall
        font.weight: Font.Bold
        text: provider.urgentCount
    }
    // Only measures the text; NotificationExpanded.qml shows it in the same way.
    readonly property Text body: NotificationBody {
        width: Theme.px(360) - 2 * Theme.padding - Theme.px(44) - Theme.px(12)
        text: provider.content.body
        maximumLineCount: provider.app.settings.notificationBodyLines
    }

    function dismiss() {
        notifications.close(content.row);
    }
}
