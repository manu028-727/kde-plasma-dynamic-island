import QtQuick
import QtTest
import "../contents/ui/controlcenter" as Tiles

Item {
    id: testRoot

    width: 500
    height: 400

    // Plasma normally provides this to every applet component.
    function i18n(text) {
        return text;
    }

    // Stands in for system/Media.qml.
    QtObject {
        id: testMedia

        property bool active: true
        property bool playing: false
        property string title: "Song"
        property string subtitle: "Artist"
        property string identity: "Player"
        property string artwork: ""
        property real length: 0
        property real progress: 0
        property bool canGoPrevious: true
        property bool canGoNext: true
        property bool canPlayPause: true
        property var calls: []

        function previous() {
            calls.push("previous");
        }

        function playPause() {
            calls.push("playPause");
        }

        function next() {
            calls.push("next");
        }
    }

    Component {
        id: tileComponent

        Tiles.MediaTile {
            width: 320
            height: 180
            media: testMedia
        }
    }

    TestCase {
        name: "MediaTile"
        when: windowShown

        function initTestCase() {
            failOnWarning(/.*/);
        }

        function init() {
            testMedia.active = true;
            testMedia.identity = "Player";
            testMedia.canGoNext = true;
            testMedia.calls = [];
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

        function button(item, icon) {
            if (item.iconName === icon)
                return item;
            for (let i = 0; i < item.children.length; ++i) {
                const found = button(item.children[i], icon);
                if (found)
                    return found;
            }
            return null;
        }

        function test_showsThePlayer() {
            const tile = createTemporaryObject(tileComponent, testRoot);
            compare(visibleTexts(tile), ["Song", "Artist", "Player"]);
            compare(tile.Accessible.name, "Song. Artist");
            testMedia.identity = "";
            compare(visibleTexts(tile), ["Song", "Artist", "Media player"]);
        }

        function test_withoutPlayer() {
            const tile = createTemporaryObject(tileComponent, testRoot);
            testMedia.active = false;
            compare(visibleTexts(tile), ["Nothing playing"]);
            compare(tile.Accessible.name, "No activity");
        }

        function test_buttons() {
            const tile = createTemporaryObject(tileComponent, testRoot);
            wait(30);
            testMedia.canGoNext = false;
            for (const icon of ["media-skip-backward", "media-playback-start", "media-skip-forward"])
                mouseClick(button(tile, icon));
            compare(testMedia.calls, ["previous", "playPause"]);
        }
    }
}
