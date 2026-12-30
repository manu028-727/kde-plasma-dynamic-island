import QtQuick
import QtTest
import "../contents/ui/theme"

Item {
    AccentChoice {
        id: choice

        base: "#26b8ff"
    }

    TestCase {
        name: "Accent"

        function same(one, other) {
            verify(Qt.colorEqual(one, other), one + " and " + other);
        }

        function cleanup() {
            choice.song = "transparent";
            choice.held = "transparent";
            choice.base = "#26b8ff";
            Theme.settled = false;
            Theme.wantedAccent = Theme.sea;
        }

        // Between two songs it doesn't fall back to its own colour.
        function test_nextSong() {
            same(choice.wanted, "#26b8ff");
            choice.song = "#e080a0";
            same(choice.wanted, "#e080a0");
            choice.song = "transparent";
            wait(200);
            same(choice.wanted, "#e080a0");
            choice.song = "#80e0a0";
            wait(700);
            same(choice.wanted, "#80e0a0");
            choice.song = "transparent";
            tryVerify(() => Qt.colorEqual(choice.wanted, "#26b8ff"), 1500);
        }

        function test_theme() {
            same(Theme.accent, "#26b8ff");
            same(Theme.progress, "#26b8ff");
            // Too dark for the black island.
            Theme.wantedAccent = "#000080";
            verify(Theme.accent.hslLightness > 0.55 && Math.abs(Theme.accent.hslHue - 0.667) < 0.02, Theme.accent);
            // Red and yellow keep their meaning for batteries and progress.
            Theme.wantedAccent = "#ff4040";
            same(Theme.progress, Theme.textSoft);
            verify(!Qt.colorEqual(Theme.accent, Theme.progress));
        }

        // It fades, but not when the island appears.
        function test_fading() {
            Theme.wantedAccent = "#80e0a0";
            same(Theme.accent, "#80e0a0");
            Theme.settled = true;
            Theme.wantedAccent = "#e080a0";
            same(Theme.accent, "#80e0a0");
            tryVerify(() => Qt.colorEqual(Theme.accent, "#e080a0"), 1500);
        }
    }
}
