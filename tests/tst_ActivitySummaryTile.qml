import QtQuick
import QtTest
import "../contents/ui/controlcenter" as Tiles

Item {
    id: testRoot
    width: 500
    height: 400

    // Plasma normally provides these to every applet component.
    function i18n(text) { return text; }
    function i18np(singular, plural, count) { return count === 1 ? singular : plural; }

    QtObject {
        id: testPlayer
        property string track: ""
        property string artist: ""
        property string album: ""
        property string identity: ""
        property string artUrl: ""
        property real length: 0
        property real position: 0
        property bool canGoPrevious: true
        property bool canGoNext: true
        property bool canPlay: true
        property bool canPause: true
    }

    QtObject {
        id: testNotifications
        property int jobsPercentage: 0
        property int unreadNotificationsCount: 1
    }

    // A notification outranks the media player, as in the real provider list.
    QtObject {
        id: testApp
        property var player: testPlayer
        readonly property bool hasPlayer: player !== null
        property bool isPlaying: false
        property bool hasJobs: false
        property bool hasNotifications: true
        readonly property bool hasActivity: true
        function activityMode() { return "notice"; }
        function primaryText() { return "Notification title"; }
        function secondaryText() { return "Notification body"; }
        function mediaPrevious() {}
        function mediaPlayPause() {}
        function mediaNext() {}
    }

    Component {
        id: tileComponent
        Tiles.ActivitySummaryTile {
            width: 320
            height: 180
            app: testApp
            notificationsSource: testNotifications
        }
    }

    TestCase {
        name: "ActivitySummaryTile"
        when: windowShown

        function initTestCase() {
            failOnWarning(/.*/);
        }

        function init() {
            testApp.player = testPlayer;
            testPlayer.track = "Song";
            testPlayer.artist = "Artist";
            testPlayer.album = "Album";
            testPlayer.identity = "Player";
        }

        function visibleTexts(item) {
            let texts = [];
            if (!item.visible)
                return texts;
            if (item.text !== undefined && String(item.text).length > 0)
                texts.push(String(item.text));
            for (let i = 0; i < item.children.length; ++i)
                texts = texts.concat(visibleTexts(item.children[i]));
            return texts;
        }

        function test_mediaTileIgnoresOtherActivities() {
            const tile = createTemporaryObject(tileComponent, testRoot, {mediaOnly: true});
            verify(tile);
            compare(visibleTexts(tile), ["Song", "Artist", "Player"]);
            compare(tile.Accessible.name, "Song. Artist");
        }

        function test_mediaTileFallbacks() {
            const tile = createTemporaryObject(tileComponent, testRoot, {mediaOnly: true});
            testPlayer.artist = "";
            compare(visibleTexts(tile), ["Song", "Album", "Player"]);
            testPlayer.track = "";
            testPlayer.album = "";
            compare(visibleTexts(tile), ["Player", "Player", "Player"]);
            testPlayer.identity = "";
            compare(visibleTexts(tile), ["Media", "Media player"]);
        }

        function test_mediaTileWithoutPlayer() {
            const tile = createTemporaryObject(tileComponent, testRoot, {mediaOnly: true});
            testApp.player = null;
            compare(visibleTexts(tile), ["Nothing playing"]);
            compare(tile.Accessible.name, "No activity");
        }

        function test_summaryTileShowsTopActivity() {
            const tile = createTemporaryObject(tileComponent, testRoot, {mediaOnly: false});
            const texts = visibleTexts(tile);
            compare(texts[0], "Notification title");
            compare(texts[1], "Notification body");
        }
    }
}
