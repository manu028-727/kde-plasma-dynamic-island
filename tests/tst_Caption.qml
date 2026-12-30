import QtQuick
import QtTest
import "../contents/ui"

Item {
    width: 400
    height: 100

    Caption {
        id: caption

        font.pixelSize: 20
        words: "Notifications"
    }

    TestCase {
        name: "Caption"
        when: windowShown

        function init() {
            caption.words = "Notifications";
            caption.shortWords = "";
            caption.width = 300;
        }

        function test_withRoom() {
            compare(caption.text, "Notifications");
            verify(!caption.truncated);
            caption.shortWords = "News";
            compare(caption.text, "Notifications");
        }

        function test_shorterWords() {
            caption.shortWords = "News";
            caption.width = caption.naturalWidth - 5;
            compare(caption.text, "News");
            verify(!caption.truncated);
            caption.width = 300;
            compare(caption.text, "Notifications");
        }

        // A little too long is no reason to cut it off.
        function test_smaller() {
            const all = caption.naturalWidth;
            caption.width = Math.ceil(all * 0.93);
            verify(!caption.truncated);
            verify(caption.contentWidth <= caption.width);
            compare(caption.naturalWidth, all);
        }

        function test_cutOff() {
            caption.width = caption.naturalWidth / 2;
            verify(caption.truncated);
        }

        // Names of songs and networks are in it, too.
        function test_isNotMarkup() {
            caption.words = "<b>A</b> & B";
            compare(caption.text, "<b>A</b> & B");
            compare(caption.textFormat, Text.PlainText);
        }
    }
}
