import QtQuick
import QtQuick.Layouts
import ".."

Rectangle {
    id: activitySummary

    required property var app
    required property var notificationsSource
    property bool mediaOnly: false
    readonly property bool showMedia: app.hasPlayer
    readonly property bool showAnyActivity: mediaOnly ? showMedia : app.hasActivity
    readonly property string summaryMode: mediaOnly ? app.hasPlayer ? "media" : "idle" : app.activityMode()
    readonly property color activityColor: mediaOnly ? "#5ac8fa" : app.isPlaying ? "#c026d3" : app.hasNotifications ? "#ff9f0a" : app.hasJobs ? "#34c759" : "#54545f"
    // The media tile describes the player even when another activity, such as a
    // notification, has a higher priority in the pill.
    readonly property string activityTitle: !mediaOnly ? app.primaryText() : showMedia ? app.player.track || app.player.identity || i18n("Media") : ""
    readonly property string activitySubtitle: !mediaOnly ? app.secondaryText() : showMedia ? app.player.artist || app.player.album || app.player.identity || "" : ""
    readonly property bool iconOnly: width < 100 || height < 62
    readonly property bool compact: width < 190 || height < 112
    readonly property real artSize: iconOnly ? Math.max(24, Math.min(width, height) - 18) : compact ? Math.max(36, Math.min(52, height - 22)) : Math.max(48, Math.min(64, height - 28))

    function previous() {
        app.mediaPrevious();
    }

    function playPause() {
        app.mediaPlayPause();
    }

    function next() {
        app.mediaNext();
    }

    radius: 22
    color: "#101116"
    border.color: "#202129"
    border.width: 1
    clip: true
    Accessible.role: Accessible.Grouping
    Accessible.name: activitySummary.showAnyActivity ? activitySummary.activityTitle + ". " + activitySummary.activitySubtitle : i18n("No activity")

    RowLayout {
        visible: !activitySummary.iconOnly
        anchors.fill: parent
        anchors.margins: activitySummary.compact ? 10 : 14
        spacing: activitySummary.compact ? 9 : 13

        MaskedArtworkTile {
            Layout.preferredWidth: activitySummary.artSize
            Layout.preferredHeight: activitySummary.artSize
            artworkSource: app.hasPlayer ? app.player.artUrl : ""
            cornerRadius: activitySummary.compact ? 12 : 16
            glyphSize: activitySummary.compact ? 28 : 36
            mode: activitySummary.summaryMode
            progress: Math.max(0, notificationsSource.jobsPercentage) / 100
            playing: app.isPlaying
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    PlasmaLabel {
                        Layout.fillWidth: true
                        text: activitySummary.showAnyActivity ? activitySummary.activityTitle : activitySummary.mediaOnly ? i18n("Nothing playing") : i18n("Ready")
                        color: "#ffffff"
                        font.pixelSize: activitySummary.compact ? 12 : 15
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                    PlasmaLabel {
                        Layout.fillWidth: true
                        text: activitySummary.showAnyActivity ? activitySummary.activitySubtitle : activitySummary.mediaOnly ? "" : i18n("Media, notifications and jobs")
                        color: "#9b9ba6"
                        font.pixelSize: activitySummary.compact ? 10 : 11
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                }
                IslandBars {
                    visible: !activitySummary.compact || width >= 260
                    Layout.preferredWidth: 36
                    Layout.preferredHeight: 28
                    color: activitySummary.activityColor
                    playing: activitySummary.mediaOnly ? app.isPlaying : app.isPlaying || app.hasJobs || app.hasNotifications
                }
            }

            ProgressBar {
                Layout.fillWidth: true
                Layout.preferredHeight: 6
                visible: !activitySummary.compact && ((!activitySummary.mediaOnly && app.hasJobs) || (app.hasPlayer && app.player.length > 0))
                from: 0
                to: !activitySummary.mediaOnly && app.hasJobs ? 100 : Math.max(1, app.player ? app.player.length : 1)
                value: !activitySummary.mediaOnly && app.hasJobs ? Math.max(0, notificationsSource.jobsPercentage) : app.player ? app.player.position : 0
                accent: !activitySummary.mediaOnly && app.hasJobs ? "#34c759" : "#5ac8fa"
            }

            RowLayout {
                visible: !activitySummary.compact
                Layout.fillWidth: true
                spacing: 8
                RowLayout {
                    visible: app.hasPlayer
                    spacing: 8
                    IslandButton { iconName: "media-skip-backward"; compact: true; tooltipText: i18n("Previous"); enabled: app.player && app.player.canGoPrevious; onClicked: activitySummary.previous() }
                    IslandButton { iconName: app.isPlaying ? "media-playback-pause" : "media-playback-start"; compact: true; emphasized: true; tooltipText: app.isPlaying ? i18n("Pause") : i18n("Play"); enabled: app.player && (app.player.canPlay || app.player.canPause); onClicked: activitySummary.playPause() }
                    IslandButton { iconName: "media-skip-forward"; compact: true; tooltipText: i18n("Next"); enabled: app.player && app.player.canGoNext; onClicked: activitySummary.next() }
                }
                PlasmaLabel {
                    Layout.fillWidth: true
                    text: activitySummary.mediaOnly ? app.hasPlayer ? app.player.identity || i18n("Media player") : "" : app.hasJobs ? i18n("Download active") : app.hasNotifications ? i18np("%1 unread", "%1 unread", notificationsSource.unreadNotificationsCount) : i18n("No activity")
                    color: "#8f9099"
                    font.pixelSize: 10
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                }
            }
        }
    }

    MaskedArtworkTile {
        visible: activitySummary.iconOnly
        anchors.centerIn: parent
        width: activitySummary.artSize
        height: width
        artworkSource: app.hasPlayer ? app.player.artUrl : ""
        cornerRadius: 10
        glyphSize: width * 0.7
        mode: activitySummary.summaryMode
        progress: Math.max(0, notificationsSource.jobsPercentage) / 100
        playing: app.isPlaying
    }

    IslandBars {
        visible: activitySummary.iconOnly && (activitySummary.mediaOnly ? app.isPlaying : app.isPlaying || app.hasJobs || app.hasNotifications) && width >= 58
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        height: 20
        spacing: 2
        color: activitySummary.activityColor
        playing: true
    }
}
