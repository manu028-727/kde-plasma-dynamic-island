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
        property string picture: ""
        property string pictureBefore: ""
        property real pictureBlend: 1
        property color accent: "#26b8ff"
        property real length: 0
        property real progress: 0
        property bool canGoPrevious: true
        property bool canGoNext: true
        property bool canPlayPause: true
        property bool canSeek: false
        property bool canShuffle: false
        property bool canRepeat: false
        property bool canRaise: false
        property bool shuffled: false
        property bool repeatsAll: false
        property bool repeatsOne: false
        property real position: 0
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
            width: 304
            height: 148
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
            if (item.visible && item.glyph === icon && item.clicked)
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

        // A small tile has no buttons, so its picture is one.
        function test_smallTile() {
            const tile = createTemporaryObject(tileComponent, testRoot, { "width": 96, "height": 96 });
            wait(30);
            compare(visibleTexts(tile), []);
            mouseClick(tile);
            compare(testMedia.calls, ["playPause"]);
        }

        function test_buttons() {
            const tile = createTemporaryObject(tileComponent, testRoot);
            wait(30);
            testMedia.canGoNext = false;
            for (const icon of ["previous", "play", "next"])
                mouseClick(button(tile, icon));
            compare(testMedia.calls, ["previous", "playPause"]);
        }
    }
}
